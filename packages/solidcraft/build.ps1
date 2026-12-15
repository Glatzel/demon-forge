$ErrorActionPreference = "Stop"
$asset = "${env:PKG_NAME}-${env:PKG_VERSION}-windows-x64-portable.zip"
gh release download "v${env:PKG_VERSION}" `
    -R "tangency-labs/${env:PKG_NAME}" `
    -p $asset `
    -O "./$asset"
7z x "./$asset" "-o./extracted" -y
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
$dir = "./extracted/${env:PKG_NAME}-${env:PKG_VERSION}-windows-x64-portable"
New-Item "$env:PREFIX/bin" -ItemType Directory -Force | Out-Null
Copy-Item "$dir/solidcraft.exe" "$env:PREFIX/bin/solidcraft.exe"
Copy-Item "$dir/solidcraft-cli.exe" "$env:PREFIX/bin/solidcraft-cli.exe"
New-Item "$env:PREFIX/Menu" -ItemType Directory -Force | Out-Null
Copy-Item "${env:RECIPE_DIR}/${env:PKG_NAME}.json" "$env:PREFIX/Menu"
