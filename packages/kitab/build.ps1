$ErrorActionPreference = "Stop"
$asset = "Kitab_${env:PKG_VERSION}_x64_portable.zip"
gh release download "v${env:PKG_VERSION}" `
    -R "t21dev/kitab" `
    -p $asset `
    -O "./$asset"
7z x "./$asset" "-o./extracted" -y
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
New-Item "$env:PREFIX/${env:PKG_NAME}" -ItemType Directory -Force | Out-Null
Copy-Item "./extracted/Kitab/*" "$env:PREFIX/${env:PKG_NAME}" -Recurse
New-Item "$env:PREFIX/Menu" -ItemType Directory -Force | Out-Null
Copy-Item "${env:RECIPE_DIR}/${env:PKG_NAME}.json" "$env:PREFIX/Menu"
