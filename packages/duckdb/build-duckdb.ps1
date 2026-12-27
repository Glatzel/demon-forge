$ROOT = git rev-parse --show-toplevel
. $ROOT/scripts/util.ps1
python scripts/windows_ci.py
cmake-build `
    -DCMAKE_BUILD_TYPE=Release `
    -DFORCE_COLORED_OUTPUT=1 `
    -DOVERRIDE_GIT_DESCRIBE="" `
    -DBUILD_UNITTESTS=OFF `
    -DENABLE_UNITTEST_CPP_TESTS=OFF
