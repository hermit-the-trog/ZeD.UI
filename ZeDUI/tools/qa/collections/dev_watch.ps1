# dev_watch.ps1: writes each "hardware changed" notice Windows sends to every program's windows, with the clock in
# ms, the device's kind and its name (the stall hunt, Dec 21 2026). A hidden window of its own; reads only.
#   pwsh -NoProfile -File dev_watch.ps1 -Out <file> -Seconds 700
# Lines: "<clock ms> DEV <what> | <kind> | <name>", also SVC lines: a network service's state when it changes.
param([string]$Out, [int]$Seconds = 700, [string[]]$Services = @("NetSetupSvc", "NlaSvc", "Netman", "DoSvc"))
Add-Type -ReferencedAssemblies System.Windows.Forms, System.ServiceProcess.ServiceController, System.ComponentModel.Primitives, System.Windows.Forms.Primitives -TypeDefinition @'
using System;
using System.IO;
using System.Runtime.InteropServices;
using System.Windows.Forms;
public class ZedDevWatch : Form {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    struct DBI { public int size; public int type; public int reserved; public Guid cls; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 400)] public string name; }
    [DllImport("user32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    static extern IntPtr RegisterDeviceNotification(IntPtr h, ref DBI f, int flags);
    string outPath; Timer end; Timer svc; string[] names; string[] last;
    public ZedDevWatch(string path, int seconds, string[] services) {
        outPath = path; names = services; last = new string[services.Length];
        ShowInTaskbar = false; WindowState = FormWindowState.Minimized; Opacity = 0; FormBorderStyle = FormBorderStyle.FixedToolWindow;
        end = new Timer(); end.Interval = seconds * 1000; end.Tick += (s, e) => { Say("DONE"); Close(); }; end.Start();
        svc = new Timer(); svc.Interval = 100; svc.Tick += (s, e) => Services(); svc.Start();
    }
    void Say(string s) { try { File.AppendAllText(outPath, DateTimeOffset.UtcNow.ToUnixTimeMilliseconds() + " " + s + "\n"); } catch { } }
    void Services() {
        for (int i = 0; i < names.Length; i++) {
            string st = "?";
            try { using (var c = new System.ServiceProcess.ServiceController(names[i])) { st = c.Status.ToString(); } } catch { }
            if (st != last[i]) { Say("SVC " + names[i] + " " + st); last[i] = st; }
        }
    }
    protected override void OnHandleCreated(EventArgs e) {
        base.OnHandleCreated(e);
        var f = new DBI(); f.size = Marshal.SizeOf(typeof(DBI)); f.type = 5;
        RegisterDeviceNotification(Handle, ref f, 4);   // every kind of device
        Say("START");
    }
    protected override void WndProc(ref Message m) {
        if (m.Msg == 0x219) {
            int w = m.WParam.ToInt32();
            string what = w == 0x8000 ? "arrived" : w == 0x8004 ? "removed" : w == 0x0007 ? "devices changed" : "0x" + w.ToString("X");
            string more = "";
            if (m.LParam != IntPtr.Zero && (w == 0x8000 || w == 0x8004)) {
                try {
                    int type = Marshal.ReadInt32(m.LParam, 4);
                    if (type == 5) { var d = (DBI)Marshal.PtrToStructure(m.LParam, typeof(DBI)); more = " | " + d.cls + " | " + d.name; }
                    else more = " | type " + type;
                } catch { }
            }
            Say("DEV " + what + more);
        } else if (m.Msg == 0x1A) { Say("MSG a setting changed | " + (m.LParam != IntPtr.Zero ? Marshal.PtrToStringAuto(m.LParam) : "")); }
        else if (m.Msg == 0x7E) { Say("MSG the display changed"); }
        else if (m.Msg == 0x218) { Say("MSG power 0x" + m.WParam.ToInt32().ToString("X")); }
        base.WndProc(ref m);
    }
}
'@
[System.Windows.Forms.Application]::Run((New-Object ZedDevWatch($Out, $Seconds, $Services)))
