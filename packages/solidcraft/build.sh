ROOT=$(git rev-parse --show-toplevel)
. "$ROOT/scripts/util.sh"
cpus=$(nproc 2>/dev/null || sysctl -n hw.ncpu)
if [ -r /proc/meminfo ]; then
    mem_mb=$(awk '/MemTotal/ { print int($2 / 1024) }' /proc/meminfo)
else
    mem_mb=$(( $(sysctl -n hw.memsize) / 1024 / 1024 ))
fi
jobs=$(( (mem_mb - 4096) / 3072 ))
if [ "$jobs" -gt "$cpus" ]; then jobs=$cpus; fi
if [ "$jobs" -lt 1 ]; then jobs=1; fi
export CARGO_BUILD_JOBS=$jobs
echo "runner: ${cpus} CPUs, ${mem_mb} MB -> CARGO_BUILD_JOBS=${CARGO_BUILD_JOBS}"
export CARGO_TARGET_DIR="$PWD/target"
cargo_build --git https://github.com/tangency-labs/solidcraft --tag "v$PKG_VERSION" --bin solidcraft-cli --config "profile.release.lto='thin'" --config profile.release.codegen-units=16 solidcraft-cli
cargo_build --git https://github.com/tangency-labs/solidcraft --tag "v$PKG_VERSION" --config "profile.release.lto='thin'" --config profile.release.codegen-units=16 solidcraft
mkdir -p "$PREFIX/Menu"
cp "${RECIPE_DIR}/${PKG_NAME}.json" "$PREFIX/Menu"
