# Used by hidden.sh. Runs a program on a second Windows desktop that is never shown. Whatever it starts stays there too,
# and all of it ends when this does. Godot's own "no focus" setting is not enough: it can still take focus as it opens.
Add-Type -TypeDefinition @'
using System; using System.ComponentModel; using System.Runtime.InteropServices;
public static class Hidden {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct SI { public int cb; public string r, desktop, title; public int x, y, w, h, cx, cy, fill, flags; public short show, r2; public IntPtr r3, i, o, e; }
  [StructLayout(LayoutKind.Sequential)] struct PI { public IntPtr process, thread; public int pid, tid; }
  [StructLayout(LayoutKind.Sequential)] struct Limits { public long a, b; public uint flags; public UIntPtr c, d; public uint e; public UIntPtr f; public uint g, h; public ulong i, j, k, l, m, n; public UIntPtr o, p, q, r; }
  [DllImport("user32.dll", SetLastError = true, CharSet = CharSet.Unicode)] static extern IntPtr CreateDesktop(string name, IntPtr a, IntPtr b, int flags, uint access, IntPtr c);
  [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)] static extern bool CreateProcess(string app, string line, IntPtr a, IntPtr b, bool inherit, uint flags, IntPtr env, string dir, ref SI si, out PI pi);
  [DllImport("kernel32.dll", SetLastError = true)] static extern IntPtr CreateJobObject(IntPtr a, string name);
  [DllImport("kernel32.dll", SetLastError = true)] static extern bool SetInformationJobObject(IntPtr job, int what, ref Limits l, int size);
  [DllImport("kernel32.dll", SetLastError = true)] static extern bool AssignProcessToJobObject(IntPtr job, IntPtr p);
  [DllImport("kernel32.dll")] static extern IntPtr GetStdHandle(int n);
  [DllImport("kernel32.dll")] static extern bool SetHandleInformation(IntPtr h, int mask, int flags);
  [DllImport("kernel32.dll")] static extern uint ResumeThread(IntPtr t);
  [DllImport("kernel32.dll")] static extern uint WaitForSingleObject(IntPtr h, uint ms);
  [DllImport("kernel32.dll")] static extern bool GetExitCodeProcess(IntPtr h, out int code);
  static void Must(bool ok) { if (!ok) throw new Win32Exception(); }
  public static int Run(string line) {
    string name = "game-tests-" + System.Diagnostics.Process.GetCurrentProcess().Id;
    Must(CreateDesktop(name, IntPtr.Zero, IntPtr.Zero, 0, 0x10000000, IntPtr.Zero) != IntPtr.Zero);
    IntPtr job = CreateJobObject(IntPtr.Zero, null); Must(job != IntPtr.Zero);
    Limits l = new Limits(); l.flags = 0x2000;                       // end everything when this program ends
    Must(SetInformationJobObject(job, 9, ref l, Marshal.SizeOf(l)));
    SI si = new SI(); si.cb = Marshal.SizeOf(si); si.desktop = name; si.flags = 0x100;
    si.i = GetStdHandle(-10); si.o = GetStdHandle(-11); si.e = GetStdHandle(-12);
    foreach (IntPtr h in new[] { si.i, si.o, si.e }) SetHandleInformation(h, 1, 1);
    PI pi; Must(CreateProcess(null, line, IntPtr.Zero, IntPtr.Zero, true, 0x08000004, IntPtr.Zero, null, ref si, out pi));
    Must(AssignProcessToJobObject(job, pi.process)); ResumeThread(pi.thread);
    WaitForSingleObject(pi.process, 0xFFFFFFFF);
    int code; GetExitCodeProcess(pi.process, out code); return code;
  }
}
'@
# Whatever is started gets the same limits: two processor cores out of all of them, and a low priority. Heavy tests have crashed the computer.
$me = Get-Process -Id $PID
$me.PriorityClass = 'BelowNormal'
if ([Environment]::ProcessorCount -ge 8) { $me.ProcessorAffinity = [IntPtr]0xF0 }
exit [Hidden]::Run((($args | ForEach-Object { '"' + ($_ -replace '(\\*)"', '$1$1\"' -replace '(\\+)$', '$1$1') + '"' }) -join ' '))
