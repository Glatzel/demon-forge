$ErrorActionPreference = "Stop"
$asset = "${env:PKG_NAME}-${env:PKG_VERSION}-windows-x64.zip"
gh release download "v${env:PKG_VERSION}" `
    -R "tangency-labs/${env:PKG_NAME}" `
    -p $asset `
    -O "./$asset"
7z x "./$asset" "-o./extracted" -y
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
$dir = "./extracted/${env:PKG_NAME}-${env:PKG_VERSION}-windows-x64"
New-Item "$env:PREFIX/bin" -ItemType Directory -Force | Out-Null
Copy-Item "$dir/fieldcraft.exe" "$env:PREFIX/bin/fieldcraft.exe"
Copy-Item "$dir/fieldcraft-cli.exe" "$env:PREFIX/bin/fieldcraft-cli.exe"
New-Item "$env:PREFIX/Menu" -ItemType Directory -Force | Out-Null
Copy-Item "${env:RECIPE_DIR}/${env:PKG_NAME}.json" "$env:PREFIX/Menu"
