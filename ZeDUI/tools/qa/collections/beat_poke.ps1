# ZeDUI/tools/qa/collections/beat_poke.ps1  (Dec 21 2026, Build; the hitch hunt): beside look_beat.lua (--arg poke),
# asks Windows about the network adapters at set moments, each a different way, and writes when (clock time in ms,
# the BEAT lines' clock). hitch_beat.py then says which asking a stop followed. It only reads: nothing is changed.
#   pwsh -NoProfile -File beat_poke.ps1 -Console <the run's console.txt> -Out <poke.log> [-Every 40]
#   -Set adapters: each adapter asked for its statistics alone, twice 6 s apart (the second with Windows' provider
#   already started), to see which adapter's answer brings the stop
param([string]$Console, [string]$Out, [int]$Every = 40, [int]$Rounds = 2, [string]$Set = "ways")
function Now { [DateTimeOffset]::Now.ToUnixTimeMilliseconds() }
function Say([string]$s) { Add-Content -LiteralPath $Out -Value $s -Encoding utf8 }
Set-Content -LiteralPath $Out -Value "poke log" -Encoding utf8
# wait for the watch to start (its T0 line), an hour at most
# (a console.txt left by the run before is older than this script's start: not that one)
$began = Get-Date
$t = 0
while ($t -lt 3600) {
    if ((Test-Path -LiteralPath $Console) -and ((Get-Item -LiteralPath $Console).CreationTime -gt $began -or (Get-Item -LiteralPath $Console).LastWriteTime -gt $began) -and
        (Select-String -LiteralPath $Console -Pattern 'ZEDQA lok PART running starts' -Quiet)) { break }
    Start-Sleep -Seconds 2; $t += 2
}
if ($t -ge 3600) { Say "no watch seen"; exit 1 }
$pokes = @(
    @{ n = "the adapters listed (Get-NetAdapter)";                 f = { Get-NetAdapter -IncludeHidden | Out-Null } },
    @{ n = "the drivers asked for link speed (root/wmi MSNdis)";   f = { Get-CimInstance -Namespace root/wmi -ClassName MSNdis_LinkSpeed -ErrorAction SilentlyContinue | Out-Null } },
    @{ n = "one adapter's statistics (Get-NetAdapterStatistics)";  f = { Get-NetAdapterStatistics -ErrorAction SilentlyContinue | Out-Null } },
    @{ n = "ipconfig /all";                                        f = { ipconfig /all | Out-Null } },
    @{ n = "Delivery Optimization's own question";                 f = { Get-CimInstance -Namespace root/StandardCimv2 -Query "SELECT * FROM MSFT_NetAdapterStatisticsSettingData WHERE Name = 'Ethernet 2'" -ErrorAction SilentlyContinue | Out-Null } },
    @{ n = "the network devices listed (Get-PnpDevice)";           f = { Get-PnpDevice -Class Net -ErrorAction SilentlyContinue | Out-Null } },
    @{ n = "nothing (a wait of the same length)";                  f = { Start-Sleep -Milliseconds 300 } }
)
if ($Set -eq "one") {
    # the live adapter's statistics every 20 s: a slow answer (about half a second) marks Windows bringing its part up
    $n = @(Get-NetAdapter | Where-Object Status -eq "Up" | Select-Object -First 1 | ForEach-Object { $_.Name })[0]
    Start-Sleep -Seconds 30
    for ($r = 1; $r -le 28; $r++) {
        $a = Now
        try { Get-NetAdapterStatistics -Name $n -ErrorAction Stop | Out-Null } catch { Say ("ERR " + $_.Exception.Message) }
        $b = Now
        Say ("POKE {0} {1} | statistics of {2}, asking {3}" -f $a, $b, $n, $r)
        Start-Sleep -Seconds 20
    }
    Say "DONE"
    exit 0
}
if ($Set -eq "adapters") {
    $pokes = @()
    foreach ($n in @(Get-NetAdapter | Sort-Object Name | ForEach-Object { $_.Name })) {
        $d = (Get-NetAdapter -Name $n).InterfaceDescription
        foreach ($k in 1, 2) {
            $pokes += @{ n = ("statistics of {0} ({1}), asking {2}" -f $n, $d, $k); name = $n; wait = $(if ($k -eq 1) { 6 } else { 28 }) }
        }
    }
    Start-Sleep -Seconds 45
    for ($r = 1; $r -le $Rounds; $r++) {
        foreach ($p in $pokes) {
            $a = Now
            try { Get-NetAdapterStatistics -Name $p.name -ErrorAction Stop | Out-Null } catch { Say ("ERR " + $p.n + ": " + $_.Exception.Message) }
            $b = Now
            Say ("POKE {0} {1} | {2}" -f $a, $b, $p.n)
            Start-Sleep -Seconds $p.wait
        }
    }
    Say "DONE"
    exit 0
}
Start-Sleep -Seconds 30
for ($r = 1; $r -le $Rounds; $r++) {
    foreach ($p in $pokes) {
        $a = Now
        try { & $p.f } catch { Say ("ERR " + $p.n + ": " + $_.Exception.Message) }
        $b = Now
        Say ("POKE {0} {1} | {2}" -f $a, $b, $p.n)
        Start-Sleep -Seconds $Every
    }
}
Say "DONE"
