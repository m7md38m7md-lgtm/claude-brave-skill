# Closes the Brave that owns a profile the way Windows does at sign-out, so every window and tab can be restored.
# A forced kill counts as a crash and the tabs do not come back. Called by brave.mjs only.
# Exit codes: 0 closed (or was not running), 1 could not close, 2 it already has the debugging port, left alone.
param([Parameter(Mandatory)][string]$DataDir, [int]$Port = 9222)

Add-Type @'
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Text;
public static class BraveWin {
  delegate bool P(IntPtr h, IntPtr l);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindowEx(IntPtr parent, IntPtr after, string cls, string name);
  [DllImport("user32.dll")] static extern bool EnumWindows(P p, IntPtr l);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] static extern IntPtr SendMessageTimeout(IntPtr h, uint m, IntPtr w, IntPtr l, uint f, uint t, out IntPtr r);
  // Each running browser has one hidden message window named after its profile folder.
  public static int Owner(string dataDir) {
    IntPtr h = FindWindowEx((IntPtr)(-3), IntPtr.Zero, "Chrome_MessageWindow", dataDir); uint p = 0;
    if (h != IntPtr.Zero) GetWindowThreadProcessId(h, out p);
    return (int)p;
  }
  public static int EndSession(int pid) {
    var o = new List<IntPtr>(); IntPtr r;
    EnumWindows((h,l)=>{ uint p; GetWindowThreadProcessId(h, out p); if (p==pid && IsWindowVisible(h)) { var s=new StringBuilder(64); GetClassName(h,s,64); if (s.ToString()=="Chrome_WidgetWin_1") o.Add(h);} return true; }, IntPtr.Zero);
    foreach (var h in o) SendMessageTimeout(h, 0x11, IntPtr.Zero, (IntPtr)1, 2, 3000, out r);
    foreach (var h in o) SendMessageTimeout(h, 0x16, (IntPtr)1, (IntPtr)1, 2, 3000, out r);
    return o.Count;
  }
}
'@

$id = [BraveWin]::Owner($DataDir)
if (-not $id) { exit 0 }
if ((Get-CimInstance Win32_Process -Filter "ProcessId=$id").CommandLine -match "--remote-debugging-port=$Port\b") { exit 2 }

$sw = [Diagnostics.Stopwatch]::StartNew(); $next = 0
while ((Get-Process -Id $id -ErrorAction SilentlyContinue) -and $sw.Elapsed.TotalSeconds -lt 25) {
    if ($sw.Elapsed.TotalSeconds -ge $next) {   # asked again every few seconds: a busy Brave can miss the first request
        $windows = [BraveWin]::EndSession($id)
        if (-not $windows -and -not $next) { break }
        $next = $sw.Elapsed.TotalSeconds + 4
    }
    Start-Sleep -Milliseconds 40
}
if (Get-Process -Id $id -ErrorAction SilentlyContinue) {
    if ($windows) { 'Brave is open and did not close. Close it by hand, then run again.'; exit 1 }
    Stop-Process -Id $id -Force   # left in the background with no window: nothing to lose
    Start-Sleep -Milliseconds 200
}
exit 0
