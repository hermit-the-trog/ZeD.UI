# ZeDUI/tools/qa/collections/wmi_starts.ps1  (Dec 21 2026, Build; the hitch hunt): Windows' own record of its hardware
# providers starting (event 5857 of Microsoft-Windows-WMI-Activity/Operational), as "<clock ms> <provider>" lines for
# hitch_beat.py. Run soon after the run: the record holds about an hour.
#   pwsh -NoProfile -File wmi_starts.ps1 -Out <run folder>\wmi_starts.txt [-Hours 2]
param([string]$Out, [double]$Hours = 2)
$ev = Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-WMI-Activity/Operational'; Id = 5857; StartTime = (Get-Date).AddHours(-$Hours) } -ErrorAction SilentlyContinue
$lines = @($ev | Sort-Object TimeCreated | ForEach-Object {
    $m = ($_.Message -replace '\s+', ' ')
    $n = if ($m -match '^(\S+) provider') { $Matches[1] } else { '?' }
    '{0} {1}' -f ([DateTimeOffset]$_.TimeCreated).ToUnixTimeMilliseconds(), $n
})
Set-Content -LiteralPath $Out -Value $lines -Encoding utf8
"$($lines.Count) provider starts written"
