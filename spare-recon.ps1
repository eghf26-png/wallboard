$ErrorActionPreference='Continue'
$adb = "$env:USERPROFILE\OneDrive - EGHF\Desktop\Frame\Repair\Package1\Repair kit3.17.1-fixed\Windows\Appupdate\platform-tools\adb.exe"
if(-not (Test-Path $adb)){ $adb = (Get-Command adb -ErrorAction SilentlyContinue).Source }
Write-Host "adb: $adb`n"
& $adb wait-for-device
Write-Host "== root attempt =="
& $adb root 2>&1 | Write-Host
Start-Sleep 2
& $adb wait-for-device
Write-Host ("id: " + (& $adb shell id 2>&1))
Write-Host "`n== device =="
Write-Host ("model:   " + (& $adb shell getprop ro.product.model))
Write-Host ("android: " + (& $adb shell getprop ro.build.version.release))
Write-Host ("sdk:     " + (& $adb shell getprop ro.build.version.sdk))
Write-Host ("abi:     " + (& $adb shell getprop ro.product.cpu.abi))
Write-Host "`n== screen =="
& $adb shell wm size 2>&1 | Write-Host
& $adb shell wm density 2>&1 | Write-Host
Write-Host "`n== webview version =="
(& $adb shell dumpsys webviewupdate 2>&1 | Select-String 'Current WebView package|versionName' | Select-Object -First 2) | ForEach-Object { Write-Host $_ }
Write-Host "`n== relevant packages =="
& $adb shell pm list packages 2>&1 | Select-String 'fully|microsoft|chrome|webview|fujia|waophoto|launcher' | ForEach-Object { Write-Host $_ }
Write-Host "`n== current home/launcher =="
& $adb shell cmd package resolve-activity -a android.intent.action.MAIN -c android.intent.category.HOME 2>&1 | Select-String 'packageName|name=' | ForEach-Object { Write-Host $_ }
Write-Host "`nDONE"
