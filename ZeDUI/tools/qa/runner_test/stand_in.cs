// ZeDUI/tools/qa/runner_test/stand_in.cs  (Dec 22 2026, QA): a stand-in for the game, to try the runners on without it. It has
// no window. It does what the runners look at: leaves the last session's console.txt for some seconds and then starts a new
// one, reads options.ini at the start and writes it again at the end, takes zedqa.autoload, says "bridge armed", and runs
// zedqa.lua each time zedqa.go changes. Of a script it knows only the lines that start with --@ :
//   --@ say <text>   --@ wait <ms>   --@ write <file under Zomboid>|<text>   --@ die
// and a script that holds "quit" or EXIT leaves the save, or closes it at the main menu. STANDIN_LOAD: ms to load (3000);
// STANDIN_DIE=load: it closes while loading. As jre64\bin\java.exe it is the test server; a script that connects to it brings
// the game in (STANDIN_NEW=1: by way of the main menu, for a new character, once).
using System; using System.IO; using System.Text; using System.Threading; using System.Globalization;
static class StandIn {
  static string Z, con; static int f = 0;
  static string Read(string p) { for (int i = 0; i < 20; i++) { try { return File.ReadAllText(p); } catch (FileNotFoundException) { return null; } catch (DirectoryNotFoundException) { return null; } catch (IOException) { Thread.Sleep(20); } } return null; }
  static void Say(string t) { for (int i = 0; i < 50; i++) { try { File.AppendAllText(con, "LOG  : Lua          f:" + (++f) + "> " + t + "\r\n"); return; } catch (IOException) { Thread.Sleep(20); } } }
  static int Main(string[] a) {
    if (Array.IndexOf(a, "zombie.network.GameServer") >= 0) { Thread.Sleep(1500); Console.WriteLine("*** SERVER STARTED ***"); Console.Out.Flush(); Thread.Sleep(Timeout.Infinite); }
    Z = Path.Combine(Environment.GetEnvironmentVariable("USERPROFILE"), "Zomboid"); bool fresh = Environment.GetEnvironmentVariable("STANDIN_NEW") == "1";
    foreach (string s in a) if (s.StartsWith("-cachedir=")) Z = s.Substring(10);
    con = Path.Combine(Z, "console.txt"); string lua = Path.Combine(Z, "Lua");
    string opt = Read(Path.Combine(Z, "options.ini"));
    string arg = string.Join(" ", a); int load; if (!int.TryParse(Environment.GetEnvironmentVariable("STANDIN_LOAD") ?? "", out load)) load = 3000;
    Thread.Sleep(4000);                       // (the old console.txt stands there for these seconds, as with the game)
    if (File.Exists(con)) { Directory.CreateDirectory(Path.Combine(Z, "Logs")); File.Copy(con, Path.Combine(Z, "Logs", "last_console.txt"), true); File.Delete(con); }
    Say("started with " + arg);
    if (Environment.GetEnvironmentVariable("STANDIN_DIE") == "load") return 1;
    Thread.Sleep(load);
    bool game = (Read(Path.Combine(lua, "zedqa.autoload")) ?? "").Trim() == "1";
    Say("mods: " + (Read(game ? Path.Combine(Z, "Saves", "Sandbox", "ZeD-QA", "mods.txt") : Path.Combine(Z, "mods", "default.txt")) ?? "none").Replace("\r", "").Replace("\n", " "));
    if (game) {
      string[] ls = (Read(Path.Combine(Z, "latestSave.ini")) ?? "").Replace("\r", "").Split('\n');
      Say("Loading WorldDictionary: " + Path.Combine(Z, "Saves", ls.Length > 1 ? ls[1].Trim() : "", ls[0].Trim()) + "\\WorldDictionary.bin");
      Say("game loading took 3 seconds"); Say("[ZeD.QA] bridge armed (in game, stand-in)");
    } else Say("[ZeD.QA] bridge armed (main menu, stand-in)");
    string seen = (Read(Path.Combine(lua, "zedqa.go")) ?? "").Trim();
    while (true) {
      Thread.Sleep(150);
      string go = (Read(Path.Combine(lua, "zedqa.go")) ?? "").Trim();
      if (go == "" || go == seen) continue;
      seen = go; string t = Read(Path.Combine(lua, "zedqa.lua")) ?? "";
      Say("[ZeD.QA] run #" + go + " ok=true");
      if (!game && (t.IndexOf("ConnectToServer") >= 0 || t.IndexOf("vwin(") >= 0)) {
        Thread.Sleep(1200);
        if (fresh && t.IndexOf("ConnectToServer") >= 0) { fresh = false; Say("[ZeD.QA] bridge armed (main menu, stand-in)"); continue; }
        game = true; Say("game loading took 1 seconds"); Say("[ZeD.QA] bridge armed (in game, stand-in)"); continue;
      }
      bool own = false;
      foreach (string raw in t.Replace("\r", "").Split('\n')) {
        int i = raw.IndexOf("--@ "); if (i < 0) continue; own = true;
        string l = raw.Substring(i + 4); int k = l.IndexOf(' '); string w = k < 0 ? l : l.Substring(0, k), r = k < 0 ? "" : l.Substring(k + 1);
        if (w == "say") Say(r);
        else if (w == "wait") Thread.Sleep(int.Parse(r, CultureInfo.InvariantCulture));
        else if (w == "die") return 1;
        else if (w == "write") { int b = r.IndexOf('|'); string p = Path.Combine(Z, r.Substring(0, b)); Directory.CreateDirectory(Path.GetDirectoryName(p)); File.WriteAllText(p, r.Substring(b + 1)); }
      }
      if (own || (t.IndexOf("quit") < 0 && t.IndexOf("EXIT") < 0)) continue;
      if (game) { game = false; Thread.Sleep(1500); Say("[ZeD.QA] bridge armed (main menu, stand-in)"); continue; }
      Thread.Sleep(800);
      if (opt != null) File.WriteAllText(Path.Combine(Z, "options.ini"), opt);
      return 0;
    }
  }
}
