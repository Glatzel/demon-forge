$ROOT = git rev-parse --show-toplevel
. $ROOT/scripts/util.ps1
$env:LIBRARY_PATH="$(realpath $PREFIX/lib):$LIBRARY_PATH"
$env:MSB_EMBED_AGENTD_PATH = Join-Path $env:SRC_DIR "agentd"
$env:MSB_SKIP_BUILD_TIME_RUNTIME_INSTALL = "1"
cargo-build --git https://github.com/superradcompany/microsandbox --tag "v$env:PKG_VERSION" microsandbox-cli
