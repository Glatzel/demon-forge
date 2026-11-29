gh release download -R google-antigravity/antigravity-cli -p "agy_cli_windows_x64.zip" `
    -O  ./agy.zip
7z x "agy.zip" "-o${env:PREFIX}/bin"
