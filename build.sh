#!/bin/sh
# build.sh - rebuild basalt in the ./build directory with Ninja, one job per CPU core.
# Configures ./build first (cmake --preset release) when it does not exist yet.
# Extra arguments are passed to ninja (e.g. ./build.sh basalt).
set -eu
cd "$(dirname "$0")"

if [ ! -f build/build.ninja ]; then
    echo "build.sh: build/ not configured; running cmake --preset release" >&2
    cmake --preset release
fi

jobs=$(nproc 2>/dev/null || getconf _NPROCESSORS_ONLN 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo "${NUMBER_OF_PROCESSORS:-}")
case "$jobs" in
    ''|*[!0-9]*) exec ninja -C build "$@" ;;
    *)          exec ninja -C build -j "$jobs" "$@" ;;
esac
