Function listen_pt($port) {
$now_prt = $port
$par_prt = (gwmi win32_process -Filter "processid='$now_prt'").parentprocessid 

$svc_n = (tasklist /svc /FO CSV | Select-String -Pattern $par_prt)
$svc_n = ($svc_n | Select-String -Pattern 'Automation Anywhere')
$svc_n = [regex]::Replace($svc_n, ".nssm[^0-9]*[0-9]*[^0-9][^0-9]", "")
Write-Output "LISTEN ports of $svc_n(PID=$par_prt)" | Out-File LISTEN_ports.txt -Force -Append
(netstat -nao | Select-String -Pattern "LISTENING.*$now_prt" | findstr /V :: ) | Out-File LISTEN_ports.txt -Force -Append
}

$regex = ‘\"[0-9]*\"’ 
$javapid = tasklist /svc /FI "IMAGENAME eq java.exe" /FO CSV | Select-String -Pattern $regex | ForEach-Object { $_.Matches } | ForEach-Object { $_.Value } 
$javapid = $javapid.Replace('"','')
Write-Output $javapid | ForEach-Object -Begin {$array = @() } -Process { listen_pt($_) } -End {$array} | Out-File LISTEN_ports.txt -Force -Append

$regex = ‘\"[0-9]*\"’ 
$javapid = tasklist /svc /FI "IMAGENAME eq traefik.exe" /FO CSV | Select-String -Pattern $regex | ForEach-Object { $_.Matches } | ForEach-Object { $_.Value } 
$javapid = $javapid.Replace('"','')
Write-Output $javapid | ForEach-Object -Begin {$array = @() } -Process { listen_pt($_) } -End {$array} | Out-File LISTEN_ports.txt -Force -Append

$regex = ‘\"[0-9]*\"’ 
$javapid = tasklist /svc /FI "IMAGENAME eq python.exe" /FO CSV | Select-String -Pattern $regex | ForEach-Object { $_.Matches } | ForEach-Object { $_.Value } 
if ($null -ne $javapid) {
 $javapid = $javapid.Replace('"','')
 Write-Output $javapid | ForEach-Object -Begin {$array = @() } -Process { listen_pt($_) } -End {$array} | Out-File LISTEN_ports.txt -Force -Append
}


