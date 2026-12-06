ROOT=$(git rev-parse --show-toplevel)
. "$ROOT/scripts/util.sh"
case "$target_platform" in
    linux-64|linux-aarch64)
        export CARGO_BUILD_JOBS=2
        ;;
esac
export CARGO_TARGET_DIR="$PWD/target"
cargo_build --git https://github.com/tangency-labs/solidcraft --tag "v$PKG_VERSION" --bin solidcraft-cli --config "profile.release.lto='thin'" --config profile.release.codegen-units=16 solidcraft-cli
cargo_build --git https://github.com/tangency-labs/solidcraft --tag "v$PKG_VERSION" --config "profile.release.lto='thin'" --config profile.release.codegen-units=16 solidcraft
mkdir -p "$PREFIX/Menu"
cp "${RECIPE_DIR}/${PKG_NAME}.json" "$PREFIX/Menu"
