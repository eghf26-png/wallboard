$ErrorActionPreference='Continue'
$adb = "$env:USERPROFILE\OneDrive - EGHF\Desktop\Frame\Repair\Package1\Repair kit3.17.1-fixed\Windows\Appupdate\platform-tools\adb.exe"
if(-not (Test-Path $adb)){ $adb = (Get-Command adb -ErrorAction SilentlyContinue).Source }
& $adb wait-for-device
Write-Host "Killing the setup/provisioning screen..."
& $adb shell am force-stop com.android.managedprovisioning 2>&1 | Write-Host
& $adb shell am force-stop com.google.android.gms 2>&1 | Write-Host
& $adb shell am force-stop de.ozerov.fully 2>&1 | Write-Host
Start-Sleep -Seconds 1
Write-Host "Sending Home..."
& $adb shell input keyevent KEYCODE_HOME 2>&1 | Write-Host
Start-Sleep -Seconds 1
Write-Host "Forcing the stock calendar launcher to the front..."
& $adb shell monkey -p com.fujia.calendar -c android.intent.category.LAUNCHER 1 2>&1 | Write-Host
Write-Host "DONE - look at the frame."
