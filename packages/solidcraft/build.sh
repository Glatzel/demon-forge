set -euo pipefail

case "${TARGET_PLATFORM:-}" in
    linux-64)
        ARCH="x86_64"
        ;;
    linux-aarch64)
        ARCH="aarch64"
        ;;
    *)
        echo "Unsupported platform: ${TARGET_PLATFORM:-unknown}" >&2
        exit 1
        ;;
esac

ASSET="${PKG_NAME}-${PKG_VERSION}-linux-${ARCH}.tar.gz"
gh release download "v${PKG_VERSION}" \
    -R "tangency-labs/${PKG_NAME}" \
    -p "$ASSET" \
    -O "./${ASSET}"

mkdir -p ./extracted "$PREFIX/bin" "$PREFIX/Menu"
tar -xzf "./${ASSET}" -C ./extracted
cp "./extracted/${PKG_NAME}-${PKG_VERSION}-linux-${ARCH}/bin/solidcraft" "$PREFIX/bin/solidcraft"
cp "./extracted/${PKG_NAME}-${PKG_VERSION}-linux-${ARCH}/bin/solidcraft-cli" "$PREFIX/bin/solidcraft-cli"
chmod +x "$PREFIX/bin/solidcraft" "$PREFIX/bin/solidcraft-cli"
cp "${RECIPE_DIR}/${PKG_NAME}.json" "$PREFIX/Menu"
