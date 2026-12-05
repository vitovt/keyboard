#!/usr/bin/env bash
set -euo pipefail

if [[ ${1:-} == --help ]]; then
    printf 'Usage: bash %s [build-directory]\nBuild a side-by-side Qt 6 Maliit test package from this checkout.\nPass an existing build directory to reuse compiled files.\n' "$0"
    exit 0
fi

repo=$(cd -- "$(dirname -- "$0")" && pwd)
if (( $# > 0 )); then
    mkdir -p -- "$1"
    work=$(realpath -- "$1")
else
    work=$(mktemp -d)
fi
prefix=/opt/maliit-keyboard-qt6
source_name=maliit-framework
source_version=2.3.0
revision=11
framework="$work/$source_name-$source_version"
pool=https://deb.debian.org/debian/pool/main/m/maliit-framework
orig="${source_name}_${source_version}.orig.tar.gz"
debian="${source_name}_${source_version}-$revision.debian.tar.xz"
dsc="${source_name}_${source_version}-$revision.dsc"

cd "$work"
printf 'Build directory: %s\n' "$work"
for file in "$orig" "$debian" "$dsc"; do
    [[ -f "$file" ]] || curl --fail --location --silent --show-error --retry 2 -o "$file" "$pool/$file"
done
printf '%s  %s\n' \
    bfc23919ac8b960243f85e8228ad7dfc28d557b52182a0b5a2a216a5c6a8057c "$orig" \
    c733cb8cf7719449e57ee972935d559fda6fd12c236326a263855c0e3a20d6b4 "$debian" \
    | sha256sum --check

# Extract a clean source on each run, so that each patch applies exactly once.
rm -rf "$framework"
dpkg-source -x "$dsc"
for compat_patch in "$repo"/packaging/neon/*.patch; do
    patch --batch --forward -d "$framework" -p1 < "$compat_patch"
done

qt_version=$(/usr/lib/qt6/bin/qtpaths --query QT_VERSION)
qt_base=$(dpkg-query -W -f='${Version}' qt6-base)
qt_wayland=$(dpkg-query -W -f='${Version}' qt6-wayland)
cmake -S "$framework" -B framework-build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$work/framework-sdk" \
    -DCMAKE_INSTALL_LIBDIR=lib -DBUILD_WITH_QT6=ON \
    -DCMAKE_MODULE_LINKER_FLAGS=-Wl,-z,defs \
    -DQtWaylandScanner_EXECUTABLE="$("/usr/lib/qt6/bin/qtpaths" --query QT_INSTALL_LIBEXECS)/qtwaylandscanner" \
    -Denable-glib=OFF -Denable-docs=OFF -Denable-tests=OFF \
    -Denable-qt-inputcontext=OFF -Denable-xcb=OFF
cmake --build framework-build --parallel "${JOBS:-6}"
cmake --install framework-build

cmake_args=()
if [[ -n ${Qt6Multimedia_DIR:-} ]]; then
    cmake_args+=("-DQt6Multimedia_DIR=$Qt6Multimedia_DIR")
fi
cmake -S "$repo" -B keyboard-build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$prefix" \
    -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_INSTALL_RPATH="$prefix/lib" \
    -DMaliit6Plugins_DIR="$work/framework-sdk/lib/cmake/Maliit6Plugins" \
    -DBUILD_WITH_QT6=ON "${cmake_args[@]}"
cmake --build keyboard-build --parallel "${JOBS:-6}"
QT_QPA_PLATFORM=offscreen ctest --test-dir keyboard-build --output-on-failure

stage=$(mktemp -d "$work/package.XXXXXX")
DESTDIR="$stage" cmake --install keyboard-build
dest="$stage$prefix"
sdk="$work/framework-sdk/lib"
cp -a "$sdk"/libmaliit6-plugins.so.2{,.*} "$dest/lib/"
install -Dm644 "$sdk/qt6/plugins/wayland-shell-integration/libinputpanel-shell.so" \
    "$dest/lib/qt6/plugins/wayland-shell-integration/libinputpanel-shell.so"
install -Dm644 "$framework/LICENSE.LGPL" "$dest/share/doc/maliit-framework/LICENSE.LGPL"
install -Dm644 "$framework/debian/copyright" "$dest/share/doc/maliit-framework/copyright"
glib-compile-schemas "$dest/share/glib-2.0/schemas"
rm -- "$dest/share/applications/com.github.maliit.keyboard.desktop" \
    "$dest/share/metainfo/com.github.maliit.keyboard.metainfo.xml"
install -Dm755 "$repo/packaging/neon/maliit-keyboard-qt6" "$stage/usr/bin/maliit-keyboard-qt6"
install -Dm644 "$repo/packaging/neon/com.github.maliit.keyboard.qt6.desktop" \
    "$stage/usr/share/applications/com.github.maliit.keyboard.qt6.desktop"
install -Dm644 "$dest/share/qlogging-categories6/maliit-keyboard.categories" \
    "$stage/usr/share/qlogging-categories6/maliit-keyboard-qt6.categories"

# Let dpkg resolve the runtime dependencies of all shipped binaries and plugins.
mkdir -p "$stage/debian" "$stage/DEBIAN"
printf 'Source: maliit-keyboard-qt6\n\nPackage: maliit-keyboard-qt6\nArchitecture: any\n' > "$stage/debian/control"
printf 'libmaliit6-plugins 2 maliit-keyboard-qt6\n' > "$stage/debian/shlibs.local"
mapfile -d '' binaries < <(find "$dest/lib" -type f -name '*.so*' -print0)
depends=$(cd "$stage" && dpkg-shlibdeps -O -xmaliit-keyboard-qt6 -l"$dest/lib" "$dest/bin/maliit-keyboard" "${binaries[@]}")
rm -- "$stage/debian/control" "$stage/debian/shlibs.local"
rmdir -- "$stage/debian"

arch=$(dpkg --print-architecture)
git_rev=$(git -C "$repo" rev-parse --short HEAD)
commit_count=$(git -C "$repo" rev-list --count HEAD)
keyboard_version=$(sed -n 's/^project(maliit-keyboard VERSION \([0-9.]*\))$/\1/p' "$repo/CMakeLists.txt")
version="${keyboard_version:?cannot read the version from CMakeLists.txt}+qt$qt_version+git$commit_count.$git_rev"
printf '%s\n' \
    'Package: maliit-keyboard-qt6' "Version: $version" "Architecture: $arch" \
    'Maintainer: Maliit Keyboard Community Fork <vitovt@users.noreply.github.com>' \
    'Section: utils' 'Priority: optional' \
    "Depends: qt6-base (= $qt_base), qt6-wayland (= $qt_wayland), qt6-declarative, plasma-integration, ocean-sound-theme, ${depends#shlibs:Depends=}" \
    'Description: Experimental Qt 6 Maliit virtual keyboard for KDE neon' \
    ' Installs alongside the regular Maliit keyboard for testing in Plasma Wayland.' \
    > "$stage/DEBIAN/control"
dpkg-deb --root-owner-group --build "$stage" "$work/maliit-keyboard-qt6_${version}_${arch}.deb"
