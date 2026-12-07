$ROOT = git rev-parse --show-toplevel
. $ROOT/scripts/util.ps1

gh release download "$env:PKG_VERSION" -R KiCad/kicad-source-mirror -p "${env:PKG_NAME}-*-x86_64.exe" `
    -O "./${env:PKG_NAME}.exe"
New-Item "$env:PREFIX/bin/${env:PKG_NAME}" -ItemType Directory -Force | Out-Null
7z x "${env:PKG_NAME}.exe" "-o$env:PREFIX/bin/${env:PKG_NAME}" -y -bd
Remove-Item "./${env:PKG_NAME}.exe" -Force
Remove-Item (Join-Path "$env:PREFIX/bin/${env:PKG_NAME}" '$*') -Recurse -Force -ErrorAction SilentlyContinue
# shortcut
New-Item "$env:PREFIX/Menu" -ItemType Directory -Force | Out-Null
Copy-Item "${env:RECIPE_DIR}/${env:PKG_NAME}.json" "$env:PREFIX/Menu"
