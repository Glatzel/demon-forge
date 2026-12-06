$ROOT = git rev-parse --show-toplevel
. $ROOT/scripts/util.ps1
$cpus = [Environment]::ProcessorCount
$memMb = [int]((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1MB)
$jobs = [math]::Floor(($memMb - 4096) / 3072)
if ($jobs -gt $cpus) { $jobs = $cpus }
if ($jobs -lt 1) { $jobs = 1 }
$env:CARGO_BUILD_JOBS = "$jobs"
Write-Output "runner: $cpus CPUs, $memMb MB -> CARGO_BUILD_JOBS=$env:CARGO_BUILD_JOBS"
cargo-build --git https://github.com/tangency-labs/fieldcraft --tag "v$env:PKG_VERSION" --config "profile.release.lto='thin'" --config profile.release.codegen-units=16 fieldcraft-cli
cargo-build --git https://github.com/tangency-labs/fieldcraft --tag "v$env:PKG_VERSION" --config "profile.release.lto='thin'" --config profile.release.codegen-units=16 fieldcraft
New-Item $env:PREFIX/Menu -ItemType Directory -Force
Copy-Item "${env:RECIPE_DIR}/${env:PKG_NAME}.json" "$env:PREFIX/Menu"
