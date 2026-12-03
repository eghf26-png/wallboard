$ErrorActionPreference='Continue'
[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
$adb = "$env:USERPROFILE\OneDrive - EGHF\Desktop\Frame\Repair\Package1\Repair kit3.17.1-fixed\Windows\Appupdate\platform-tools\adb.exe"
if(-not (Test-Path $adb)){ $adb = (Get-Command adb -ErrorAction SilentlyContinue).Source }
$work = Join-Path $env:TEMP 'fullyinstall'; New-Item -ItemType Directory -Force -Path $work | Out-Null
$apk = Join-Path $work 'fully.apk'
Write-Host "adb: $adb"
& $adb wait-for-device
if(-not (Test-Path $apk)){
  Write-Host "Downloading Fully Kiosk..."
  Invoke-WebRequest 'https://www.fully-kiosk.com/files/2026/10/Fully-Kiosk-Browser-v1.61.4.apk' -OutFile $apk -UseBasicParsing
}
Write-Host ("APK: {0:N1} MB" -f ((Get-Item $apk).Length/1MB))
Write-Host "`n== installing =="
& $adb install -r "$apk" 2>&1 | Write-Host
Write-Host "`n== confirm installed =="
& $adb shell pm list packages de.ozerov.fully 2>&1 | Write-Host
Write-Host "DONE"
