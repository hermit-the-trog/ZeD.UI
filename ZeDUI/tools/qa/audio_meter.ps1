# audio_meter.ps1 (QA, Dec 4 2026): QA's ear. Samples the default playback device's peak level (Windows' own meter,
# the one the volume mixer shows) every -EveryMs for -Seconds and writes "<epoch ms> <peak 0..1>" lines to -Out.
param([int]$Seconds = 300, [int]$EveryMs = 50, [Parameter(Mandatory)][string]$Out)
$ErrorActionPreference = "Stop"
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace ZedQAAudio {
    [ComImport, Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IMMDeviceEnumerator {
        [PreserveSig] int EnumAudioEndpoints(int dataFlow, int stateMask, out IntPtr devices);
        [PreserveSig] int GetDefaultAudioEndpoint(int dataFlow, int role, out IMMDevice device);
    }
    [ComImport, Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IMMDevice {
        [PreserveSig] int Activate(ref Guid iid, int clsCtx, IntPtr activationParams, [MarshalAs(UnmanagedType.IUnknown)] out object iface);
    }
    [ComImport, Guid("C02216F6-8C67-4B5B-9D00-D008E73E0064"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IAudioMeterInformation {
        [PreserveSig] int GetPeakValue(out float peak);
    }
    [ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")]
    class MMDeviceEnumerator { }
    public static class Meter {
        static IAudioMeterInformation meter;
        public static void Open() {
            var en = (IMMDeviceEnumerator)new MMDeviceEnumerator();
            IMMDevice dev;
            Marshal.ThrowExceptionForHR(en.GetDefaultAudioEndpoint(0, 0, out dev));   // eRender, eConsole
            Guid iid = typeof(IAudioMeterInformation).GUID;
            object o;
            Marshal.ThrowExceptionForHR(dev.Activate(ref iid, 23, IntPtr.Zero, out o)); // CLSCTX_ALL
            meter = (IAudioMeterInformation)o;
        }
        public static float Peak() { float p; Marshal.ThrowExceptionForHR(meter.GetPeakValue(out p)); return p; }
    }
}
'@
[ZedQAAudio.Meter]::Open()
$w = New-Object System.IO.StreamWriter($Out, $false)
$w.AutoFlush = $true
$inv = [Globalization.CultureInfo]::InvariantCulture
$end = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds() + $Seconds * 1000
while ([DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds() -lt $end) {
    $t = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()
    $p = [ZedQAAudio.Meter]::Peak()
    $w.WriteLine("$t " + $p.ToString("0.0000", $inv))
    Start-Sleep -Milliseconds $EveryMs
}
$w.Close()
