$ErrorActionPreference = "Stop"
$ROOT = git rev-parse --show-toplevel
. $ROOT/scripts/util.ps1

$bunVersion = "1.4.5"
$vscodeVersion = ($env:PKG_VERSION -split '\.')[0..2] -join '.'

# Keep the source tree and tools in a short path: VS Code's node_modules paths are long.
$work = "C:\rscode-build"
if (Test-Path $work) { Remove-Item $work -Recurse -Force }
New-Item -ItemType Directory -Force $work | Out-Null

# The upstream build scripts use Git for Windows tools (bash, patch, find, tar, du).
$gitExe = (Get-Command git -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
$gitRoot = $null
$gitCandidates = @()
if ($gitExe) { $gitCandidates += (Split-Path (Split-Path $gitExe -Parent) -Parent) }
$gitCandidates += @((Join-Path $env:ProgramFiles 'Git'), (Join-Path ${env:ProgramFiles(x86)} 'Git'))
foreach ($candidate in $gitCandidates) {
    if ($candidate -and (Test-Path (Join-Path $candidate 'usr\bin'))) { $gitRoot = $candidate; break }
}
if (-not $gitRoot) { throw "Git for Windows not found" }
git config --global core.autocrlf false
git config --global core.eol lf
git config --global core.longpaths true
New-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" `
    -Name "LongPathsEnabled" -PropertyType DWord -Value 1 -Force | Out-Null

$env:VSCODE_SKIP_NODE_VERSION_CHECK = "1"
if ($env:GH_TOKEN) { $env:GITHUB_TOKEN = $env:GH_TOKEN }

# Bun 1.4.5, as the upstream build pins it.
$bunDir = Join-Path $work 'bun'
$bunZip = Join-Path $work 'bun-windows-x64.zip'
Push-Location $work
try {
    gh release download "bun-v$bunVersion" -R oven-sh/bun -p "bun-windows-x64.zip" -O $bunZip
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    New-Item -ItemType Directory -Force $bunDir | Out-Null
    7z x $bunZip "-o$bunDir" -y | Out-Null
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
finally { Pop-Location }
$bunExe = Get-ChildItem $bunDir -Recurse -Filter bun.exe | Select-Object -First 1
if (-not $bunExe) { throw "bun.exe not found" }
$env:Path = "$($bunExe.DirectoryName);$env:Path"

# cargo-gc 0.2.0, as the upstream build pins it.
$cargoGcRoot = Join-Path $work 'cargo-gc'
$savedTarget = $env:CARGO_TARGET_DIR
$env:CARGO_TARGET_DIR = Join-Path $work 'cargo-gc-target'
Push-Location $work
try {
    cargo install cargo-gc --version 0.2.0 --locked --root $cargoGcRoot
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
finally {
    Pop-Location
    $env:CARGO_TARGET_DIR = $savedTarget
}
$env:Path = "$(Join-Path $cargoGcRoot 'bin');$env:Path"
$basePath = $env:Path
# Git for Windows' usr/bin also has link.exe, which must not shadow MSVC's linker.
$unixPath = "$gitRoot\mingw64\bin;$gitRoot\usr\bin;$gitRoot\bin;$basePath"

$src = Join-Path $work 'src'
Push-Location $work
try {
    git clone --branch "v$env:PKG_VERSION" --depth 1 https://github.com/rokartur/rscode.git $src
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
finally { Pop-Location }

Push-Location $src
try {
    git clone --branch $vscodeVersion --depth 1 https://github.com/microsoft/vscode.git upstream
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    Push-Location upstream
    try {
        npx -y pnpm@12.26.0 install
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        npx -y pnpm@12.26.0 run compile
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
    finally { Pop-Location }

    $env:Path = $unixPath
    bash port/tools/fetch-builtin-extensions
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    bun port/tools/build-exthost
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    $env:Path = $basePath

    $cargoArgs = @(
        'gc'
        'build'
        '--release'
        '--locked'
        '-p'
        'app'
        '--config', 'profile.release.debug=false'
        '--config', 'profile.release.strip=true'
    )
    if ($env:GITHUB_EVENT_NAME -eq "push") {
        $cargoArgs += @(
            '--config', 'profile.release.codegen-units=1'
            '--config', 'profile.release.lto=true'
            '--config', 'profile.release.opt-level=3'
        )
    }
    else {
        $cargoArgs += @(
            '--config', 'profile.release.codegen-units=256'
            '--config', 'profile.release.lto=false'
            '--config', 'profile.release.opt-level=0'
        )
    }
    Push-Location native
    try {
        cargo @cargoArgs
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
    finally { Pop-Location }

    $env:Path = $unixPath
    bun port/tools/package-windows
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    $env:Path = $basePath

    $targetDir = if ($env:CARGO_TARGET_DIR) { $env:CARGO_TARGET_DIR } else { Join-Path $src 'native/target' }
    $appDir = Join-Path $targetDir 'RSCode-win32-x64'
    if (-not (Test-Path $appDir)) { throw "Packaged app not found at $appDir" }

    New-Item "$env:PREFIX/${env:PKG_NAME}" -ItemType Directory -Force | Out-Null
    Copy-Item "$appDir/*" "$env:PREFIX/${env:PKG_NAME}" -Recurse -Force
    New-Item "$env:PREFIX/Menu" -ItemType Directory -Force | Out-Null
    Copy-Item "${env:RECIPE_DIR}/${env:PKG_NAME}.json" "$env:PREFIX/Menu"
}
finally { Pop-Location }
