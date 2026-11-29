gh release download -R google-antigravity/antigravity-cli -p "agy_cli_windows_x64.zip" `
    -O  ./agy.zip
7z x "agy.zip" "-o${env:PREFIX}/bin"
Rename-Item ${env:PREFIX}/bin/antigravity.exe ${env:PREFIX}/bin/agy.exe
Copy-Item $env:RECIPE_DIR/etc/ $env:PREFIX/ -recurse
