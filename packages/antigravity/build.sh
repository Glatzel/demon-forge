case "${TARGET_PLATFORM:-}" in
    linux-64)
        gh release download -R google-antigravity/antigravity-cli -p "agy_cli_linux_x64.tar.gz" -O  ./agy.tar.gz
        ;;
    linux-aarch64)
        gh release download -R google-antigravity/antigravity-cli -p "agy_cli_linux_arm64.tar.gz" -O  ./agy.tar.gz
        ;;
    osx-arm64)
        gh release download -R google-antigravity/antigravity-cli -p "agy_cli_mac_arm64.tar.gz" -O  ./agy.tar.gz
        ;;
    *)
        echo "Unsupported platform: ${TARGET_PLATFORM:-unknown}" >&2
        exit 1
        ;;
esac
mkdir -p "${PREFIX}/bin"
tar -xzf "agy.tar.gz" -C "${PREFIX}/bin"
ln -sf ./antigravity "$PREFIX/bin/agy"
cp -r "$RECIPE_DIR/etc" "$PREFIX/"
