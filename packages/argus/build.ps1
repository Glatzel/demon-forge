$ROOT = git rev-parse --show-toplevel
. $ROOT/scripts/util.ps1

$env:ARGUS_BUILD_METADATA = ""
$targetDir = if ($env:CARGO_TARGET_DIR) { $env:CARGO_TARGET_DIR } else { Join-Path (Get-Location).Path "target" }
$targetRelease = if ($env:CARGO_BUILD_TARGET) {
    Join-Path $targetDir "$env:CARGO_BUILD_TARGET/release"
} else {
    Join-Path $targetDir "release"
}

$cargo_arg = @(
    'build'
    '--locked'
    '--release'
    '--config', 'profile.release.debug=false'
    '--config', 'profile.release.strip=true'
    '--config', 'build.rustflags=["-C","target-cpu=x86-64-v3"]'
)
if ($env:GITHUB_EVENT_NAME -eq "push") {
    $cargo_arg += @(
        '--config', 'profile.release.codegen-units=1'
        '--config', 'profile.release.lto=true'
        '--config', 'profile.release.opt-level=3'
    )
} else {
    $cargo_arg += @(
        '--config', 'profile.release.codegen-units=256'
        '--config', 'profile.release.lto=false'
        '--config', 'profile.release.opt-level=0'
    )
}

cargo @cargo_arg -p argus-service --bins
$env:ARGUS_BUILD_ASSETS = $targetRelease
cargo @cargo_arg -p argus --bin argus

New-Item "$env:PREFIX/bin" -ItemType Directory -Force | Out-Null
Copy-Item (Join-Path $targetRelease "argus.exe") "$env:PREFIX/bin/argus.exe"
New-Item "$env:PREFIX/Menu" -ItemType Directory -Force | Out-Null
Copy-Item "${env:RECIPE_DIR}/${env:PKG_NAME}.json" "$env:PREFIX/Menu"
Copy-Item "./resources/icons/icon.ico" "$env:PREFIX/Menu/${env:PKG_NAME}.ico"
