$ErrorActionPreference = "Stop"
$asset = "usque-v${env:PKG_VERSION}-windows-x64-v2.msi"
gh release download "v${env:PKG_VERSION}" `
    -R "GeorgeXie2333/usque-app" `
    -p $asset `
    -O "./$asset"

$msi = (Resolve-Path "./$asset").Path
$extractDir = Join-Path (Get-Location).Path "extracted"
New-Item $extractDir -ItemType Directory -Force | Out-Null
$proc = Start-Process msiexec.exe -ArgumentList "/a", "`"$msi`"", "/qn", "TARGETDIR=`"$extractDir`"" -Wait -PassThru
if ($proc.ExitCode -ne 0) { throw "msiexec /a failed with exit code $($proc.ExitCode)" }

$usqueExe = Get-ChildItem -Path $extractDir -Recurse -Filter "usque.exe" | Select-Object -First 1
if (-not $usqueExe) { throw "usque.exe not found in extracted MSI" }
$appDir = $usqueExe.DirectoryName

$destDir = "$env:PREFIX/bin/${env:PKG_NAME}"
New-Item $destDir -ItemType Directory -Force | Out-Null
Get-ChildItem -Path $appDir -Exclude "*.msi" | Copy-Item -Destination $destDir -Recurse -Force

New-Item "$env:PREFIX/Menu" -ItemType Directory -Force | Out-Null
Copy-Item "${env:RECIPE_DIR}/${env:PKG_NAME}.json" "$env:PREFIX/Menu"
