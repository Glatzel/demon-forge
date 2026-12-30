$ROOT = git rev-parse --show-toplevel
. $ROOT/scripts/util.ps1
cargo-build --features vendored-openssl --git https://github.com/rust-lang/rustup --tag "$env:PKG_VERSION" rustup
Copy-Item $env:RECIPE_DIR/win/etc/ $env:PREFIX/ -recurse
New-item $env:PREFIX/.cargo/bin -itemtype directory
Copy-Item $env:RECIPE_DIR/cargo/config.toml $env:PREFIX/.cargo/config.toml
Move-Item $env:PREFIX/bin/rustup-init.exe $env:PREFIX/.cargo/bin/rustup.exe
foreach($i in @(
        "cargo"
        "cargo-clippy"
        "cargo-fmt"
        "cargo-miri"
        "clippy-driver"
        "rls"
        "rust-analyzer"
        "rust-gdb"
        "rust-gdbgui"
        "rust-lldb"
        "rustc"
        "rustdoc"
        "rustfmt"
        "rustup"
    ))
{
    Copy-Item "$env:PREFIX/.cargo/bin/rustup.exe" "$env:PREFIX/bin/$i.exe"
}
