# Downloads the Dragon Touch TM15 repair packages to the Frame folder and unzips them.
$ErrorActionPreference='Continue'
[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
$dir = Join-Path "$env:USERPROFILE\OneDrive - EGHF\Desktop\Frame" 'Repair'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
Write-Host "Saving to: $dir`n"

$pkgs = @(
  @{ id='1wTHGvjW7jXN8vS3dUyA6apW5xyG5qSUl'; zip='RepairKit1.zip'; out='Package1' },
  @{ id='1OzUlsFjjTySe2uq-urCBhOK2ludM27Vd'; zip='RepairKit2.zip'; out='Package2' }
)
foreach($p in $pkgs){
  $zipPath = Join-Path $dir $p.zip
  $url = "https://drive.usercontent.google.com/download?id=$($p.id)&export=download&confirm=t"
  Write-Host "Downloading $($p.zip) ..."
  try { Invoke-WebRequest -Uri $url -OutFile $zipPath -UseBasicParsing } catch { Write-Host "  download error: $($_.Exception.Message)" }
  if(Test-Path $zipPath){
    $sz = (Get-Item $zipPath).Length
    $b = [System.IO.File]::ReadAllBytes($zipPath)
    $isZip = ($b.Length -gt 1 -and $b[0] -eq 80 -and $b[1] -eq 75)
    Write-Host ("  {0:N1} MB; zip={1}" -f ($sz/1MB), $isZip)
    if($isZip){
      $outDir = Join-Path $dir $p.out
      if(Test-Path $outDir){ Remove-Item $outDir -Recurse -Force }
      try { Expand-Archive -Path $zipPath -DestinationPath $outDir -Force; Write-Host "  extracted to $outDir" } catch { Write-Host "  unzip error: $($_.Exception.Message)" }
    } else {
      Write-Host "  Not a zip - Drive likely returned a warning page. Download this one by hand from the share link."
    }
  }
}
Write-Host "`nupdate.bat location(s):"
Get-ChildItem -Path $dir -Recurse -Filter update.bat -ErrorAction SilentlyContinue | ForEach-Object { Write-Host ("  " + $_.FullName) }
Write-Host "`nDONE"
