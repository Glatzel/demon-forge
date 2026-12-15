set -euo pipefail

case "${TARGET_PLATFORM:-}" in
    linux-64)
        ARCH="x86_64"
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
cp "./extracted/${PKG_NAME}-${PKG_VERSION}-linux-${ARCH}/bin/fieldcraft" "$PREFIX/bin/fieldcraft"
cp "./extracted/${PKG_NAME}-${PKG_VERSION}-linux-${ARCH}/bin/fieldcraft-cli" "$PREFIX/bin/fieldcraft-cli"
chmod +x "$PREFIX/bin/fieldcraft" "$PREFIX/bin/fieldcraft-cli"
cp "${RECIPE_DIR}/${PKG_NAME}.json" "$PREFIX/Menu"
