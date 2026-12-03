$ErrorActionPreference='Continue'
$adb = "$env:USERPROFILE\OneDrive - EGHF\Desktop\Frame\Repair\Package1\Repair kit3.17.1-fixed\Windows\Appupdate\platform-tools\adb.exe"
if(-not (Test-Path $adb)){ $adb = (Get-Command adb -ErrorAction SilentlyContinue).Source }
$url='https://eghf26-png.github.io/wallboard/'
& $adb wait-for-device
Write-Host "Launching the board on the frame..."
& $adb shell am start -a android.intent.action.VIEW -d "$url" -n de.ozerov.fully/de.ozerov.fully.MainActivity 2>&1 | Write-Host
Write-Host "DONE - look at the frame."
