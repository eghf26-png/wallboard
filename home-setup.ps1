# Home frame setup — W James board, hands-off (no Microsoft login on the frame).
$ErrorActionPreference='Continue'
$adb = "$env:USERPROFILE\OneDrive - EGHF\Desktop\Frame\Repair\Package1\Repair kit3.17.1-fixed\Windows\Appupdate\platform-tools\adb.exe"
if(-not (Test-Path $adb)){ $adb=(Get-Command adb -ErrorAction SilentlyContinue).Source }
$URL = "https://eghf26-png.github.io/wallboard/home/"
$PP  = "/data/data/de.ozerov.fully/shared_prefs/de.ozerov.fully_preferences.xml"
$log = "$env:USERPROFILE\OneDrive - EGHF\Desktop\Frame\out.txt"
"=== home-setup $(Get-Date) ===" | Set-Content $log
& $adb wait-for-device
& $adb root | Out-Null
Start-Sleep 2

Write-Host "1/8 disabling the device-owner provisioning trap"
& $adb shell settings put global device_provisioned 1 2>&1 | Add-Content $log
& $adb shell settings put secure user_setup_complete 1 2>&1 | Add-Content $log
& $adb shell pm disable-user --user 0 com.android.managedprovisioning 2>&1 | Add-Content $log

Write-Host "2/8 installing Fully Kiosk"
$apk="$env:TEMP\fully.apk"
if(-not (Test-Path $apk)){ try{ Invoke-WebRequest "https://www.fully-kiosk.com/files/2026/10/Fully-Kiosk-Browser-v1.61.4.apk" -OutFile $apk }catch{ $_ | Add-Content $log } }
(& $adb install -r $apk) 2>&1 | Add-Content $log

Write-Host "3/8 creating Fully settings file"
& $adb shell monkey -p de.ozerov.fully -c android.intent.category.LAUNCHER 1 2>&1 | Out-Null
Start-Sleep 4
& $adb shell am force-stop com.android.managedprovisioning 2>&1 | Out-Null
& $adb shell am force-stop de.ozerov.fully 2>&1 | Out-Null
Start-Sleep 1

Write-Host "4/8 pointing Fully at the board and locking portrait"
$prefs = @"
<?xml version='1.0' encoding='utf-8' standalone='yes' ?>
<map>
    <string name="startURL">$URL</string>
    <string name="forceScreenOrientation">1</string>
</map>
"@
Set-Content -Path "$env:TEMP\fp.xml" -Value $prefs -Encoding ascii
& $adb push "$env:TEMP\fp.xml" /sdcard/fp.xml 2>&1 | Add-Content $log
& $adb shell "cat /sdcard/fp.xml > $PP" 2>&1 | Add-Content $log
"prefs now:" | Add-Content $log
& $adb shell cat $PP 2>&1 | Add-Content $log

Write-Host "5/8 making Fully the home app"
& $adb shell pm enable de.ozerov.fully/de.ozerov.fully.LauncherReplacement 2>&1 | Add-Content $log
& $adb shell pm disable de.ozerov.fully/de.ozerov.fully.FakeLauncher 2>&1 | Add-Content $log
& $adb shell cmd package set-home-activity de.ozerov.fully/.LauncherReplacement 2>&1 | Add-Content $log
& $adb shell pm disable-user --user 0 com.fujia.calendar 2>&1 | Add-Content $log

Write-Host "6/8 granting Fully its permissions"
& $adb shell appops set de.ozerov.fully SYSTEM_ALERT_WINDOW allow 2>&1 | Add-Content $log
& $adb shell appops set de.ozerov.fully GET_USAGE_STATS allow 2>&1 | Add-Content $log

Write-Host "7/8 keep awake + rotation backstop"
& $adb shell settings put system screen_off_timeout 2147483647 2>&1 | Add-Content $log
& $adb shell settings put global stay_on_while_plugged_in 3 2>&1 | Add-Content $log
& $adb shell settings put system accelerometer_rotation 0 2>&1 | Add-Content $log
& $adb shell settings put system user_rotation 0 2>&1 | Add-Content $log

Write-Host "8/8 launching the board"
& $adb shell am force-stop de.ozerov.fully 2>&1 | Out-Null
& $adb shell input keyevent KEYCODE_HOME 2>&1 | Out-Null
Start-Sleep 8
(& $adb shell dumpsys activity activities | Select-String "ResumedActivity") 2>&1 | Add-Content $log
& $adb shell screencap -p /sdcard/frame.png 2>&1 | Out-Null
& $adb pull /sdcard/frame.png "$env:USERPROFILE\OneDrive - EGHF\Desktop\Frame\frame.png" 2>&1 | Add-Content $log
"=== DONE ===" | Add-Content $log
Write-Host "DONE - look at the frame, and say done."
