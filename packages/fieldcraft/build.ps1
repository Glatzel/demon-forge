$ROOT = git rev-parse --show-toplevel
. $ROOT/scripts/util.ps1
cargo-build --git https://github.com/tangency-labs/fieldcraft --tag "v$env:PKG_VERSION" --config "profile.release.lto='thin'" --config profile.release.codegen-units=16 fieldcraft-cli
cargo-build --git https://github.com/tangency-labs/fieldcraft --tag "v$env:PKG_VERSION" --config "profile.release.lto='thin'" --config profile.release.codegen-units=16 fieldcraft
New-Item $env:PREFIX/Menu -ItemType Directory -Force
Copy-Item "${env:RECIPE_DIR}/${env:PKG_NAME}.json" "$env:PREFIX/Menu"
