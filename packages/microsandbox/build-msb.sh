ROOT=$(git rev-parse --show-toplevel)
. "$ROOT/scripts/util.sh"
export LIBRARY_PATH="$(realpath $PREFIX/lib):$LIBRARY_PATH"
export MSB_EMBED_AGENTD_PATH="$SRC_DIR/agentd"
export MSB_SKIP_BUILD_TIME_RUNTIME_INSTALL=1
cargo_build --git https://github.com/superradcompany/microsandbox --tag "v$PKG_VERSION" microsandbox-cli
