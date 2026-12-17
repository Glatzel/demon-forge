$ErrorActionPreference = "Stop"
New-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" `
    -Name "LongPathsEnabled" -PropertyType DWord -Value 1 -Force | Out-Null
$asset = "RSCode-${env:PKG_VERSION}-win32-x64.zip"
gh release download "v${env:PKG_VERSION}" `
    -R "rokartur/rscode" `
    -p $asset `
    -O "./$asset"
7z x "./$asset" "-o./extracted" -y
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
New-Item "$env:PREFIX/${env:PKG_NAME}" -ItemType Directory -Force | Out-Null
Copy-Item "./extracted/*" "$env:PREFIX/${env:PKG_NAME}" -Recurse
New-Item "$env:PREFIX/Menu" -ItemType Directory -Force | Out-Null
Copy-Item "${env:RECIPE_DIR}/${env:PKG_NAME}.json" "$env:PREFIX/Menu"
