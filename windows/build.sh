#!/usr/bin/env bash
# Build the portable Windows IMSProg from the MSYS2 UCRT64 (or MINGW64) shell:
#   ./windows/build.sh            configure + build + deploy in windows/build
#   ./windows/build.sh --clean    start from an empty build folder
#   ./windows/build.sh --deps     install the MSYS2 packages first
# Extra arguments after "--" go to cmake, e.g.: ./windows/build.sh -- -DWIN_BUILD=1

set -euo pipefail

case "${MSYSTEM:-}" in
	UCRT64|MINGW64) ;;
	*) echo "Run this from the MSYS2 UCRT64 or MINGW64 shell (MSYSTEM=${MSYSTEM:-unset})" >&2; exit 1 ;;
esac

here=$(cd "$(dirname "$0")" && pwd)
build=$here/build
cmake_args=()

while [ $# -gt 0 ]; do
	case "$1" in
		--clean) find "$build" -mindepth 1 ! -name .gitkeep -exec rm -rf {} + 2>/dev/null || true ;;
		--deps)
			p=$MINGW_PACKAGE_PREFIX
			pacman -S --needed --noconfirm patch \
				"$p-gcc" "$p-binutils" "$p-pkgconf" "$p-cmake" "$p-ninja" \
				"$p-qt6-base" "$p-qt6-tools" "$p-libusb" "$p-libftdi" ;;
		--) shift; cmake_args+=("$@"); break ;;
		*) echo "Unknown option: $1" >&2; exit 1 ;;
	esac
	shift
done

mkdir -p "$build"
cd "$build"
cmake .. -G Ninja -DCMAKE_BUILD_TYPE=Release "${cmake_args[@]}"
cmake --build . --parallel
