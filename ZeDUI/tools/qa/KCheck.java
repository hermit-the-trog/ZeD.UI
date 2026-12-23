import java.io.*;
import java.lang.reflect.*;
import java.nio.file.*;
import java.util.*;

// Compiles (parses) each Lua file with the game's Kahlua compiler via reflection. Never executes the chunk.
// Twice each (Dec 22 2026, QA): as the game does it for a player, and as it does with -debug, where a function may declare
// 200 locals in all, closed blocks and loops included: Settings.lua went over that day, only a run with -debug showed it,
// and this check, which looked the first way alone, passed it.
//   KCheck <files...>     or     KCheck @list.txt  (one path a line)
// Exit code: 0 every file parsed both ways, 1 one did not, 2 nothing to look at. static_checks.py builds and runs it.
public class KCheck {
    static int most(Object proto) throws Exception {
        int[] n = (int[]) proto.getClass().getField("locvarlines").get(proto);
        int m = n == null ? 0 : n.length;
        Object[] in = (Object[]) proto.getClass().getField("prototypes").get(proto);
        if (in != null) for (Object p : in) if (p != null) m = Math.max(m, most(p));
        return m;
    }

    public static void main(String[] args) throws Exception {
        List<String> files = new ArrayList<>();
        for (String a : args) {
            if (a.startsWith("@")) files.addAll(Files.readAllLines(Paths.get(a.substring(1)))); else files.add(a);
        }
        files.removeIf(String::isBlank);
        Class<?> lc = Class.forName("se.krka.kahlua.luaj.compiler.LuaCompiler");
        Class<?> kt = Class.forName("se.krka.kahlua.vm.KahluaTable");
        Method m = lc.getMethod("loadis", InputStream.class, String.class, kt);
        Field debug = Class.forName("zombie.core.Core").getField("debug");
        int bad = 0, top = 0;
        String topAt = "";
        for (String path : files) {
            String why = null;
            for (boolean d : new boolean[] { false, true }) {
                debug.setBoolean(null, d);
                try (InputStream in = new FileInputStream(path)) {
                    Object f = m.invoke(null, in, new File(path).getName(), null);
                    if (d) {
                        int n = most(f.getClass().getField("prototype").get(f));
                        if (n > top) { top = n; topAt = new File(path).getName(); }
                    }
                } catch (InvocationTargetException e) {
                    why = (d ? "with -debug only: " : "") + e.getCause();
                } catch (Throwable t) {
                    why = String.valueOf(t);
                }
                if (why != null) break;
            }
            if (why != null) bad++;
            System.out.println(why == null ? "OK    " + path : "FAIL  " + path + "  ->  " + why);
        }
        System.out.println("KCheck: " + files.size() + " files, " + bad + " failed; the most locals in one function: " + top + " of 200 (" + topAt + ")");
        System.out.println(files.isEmpty() ? "NOTHING TO CHECK" : bad == 0 ? "ALL PARSED" : (bad + " FAILED"));
        System.exit(files.isEmpty() ? 2 : bad == 0 ? 0 : 1);
    }
}
