#!/usr/bin/env bash
# Build the KDE neon maliit-framework packages with the patches in packaging/neon/.
# The system Qt 5 keyboard uses this framework. The Qt 6 build (build4neon-qt6.sh)
# applies the same patches to its own framework copy.
set -euo pipefail

package=maliit-framework

if [[ ${1:-} == -h || ${1:-} == --help ]]; then
    printf 'Usage: bash %s [build-root]\nDefault build root: ~/build/maliit-framework\n' "$0"
    printf 'Install the build dependencies first: sudo apt-get build-dep %s\n' "$package"
    exit 0
fi

fail() {
    printf '[!] %s\n' "$*" >&2
    exit 1
}

for cmd in apt-cache apt-get dch dpkg-buildpackage; do
    command -v "$cmd" >/dev/null 2>&1 || fail "Required command not found: $cmd"
done

repo=$(cd -- "$(dirname -- "$0")" && pwd)
patches=("$repo"/packaging/neon/*.patch)
[[ -e ${patches[0]} ]] || fail "No patches found in $repo/packaging/neon"

version=$(apt-cache showsrc "$package" | awk '/^Version:/ && !seen { print $2; seen = 1 }')
[[ -n $version ]] || fail "No source package for $package. Enable the deb-src repositories."

session="${1:-$HOME/build/maliit-framework}/build-$(date -u +%Y%m%d-%H%M%S)"
mkdir -p "$session"
cd "$session"
printf '[*] Build directory: %s\n' "$session"

apt-get source "$package=$version"
tree=$(find "$session" -mindepth 1 -maxdepth 1 -type d -name "$package-*" -print -quit)
[[ -d $tree/debian ]] || fail "Extracted source tree not found in $session"

# dpkg-buildpackage applies the new patches of the series file before the build
for patch_file in "${patches[@]}"; do
    name=$(basename "$patch_file")
    cp "$patch_file" "$tree/debian/patches/$name"
    printf '%s\n' "$name" >> "$tree/debian/patches/series"
done

cd "$tree"
DEBEMAIL="${DEBEMAIL:-local@localhost}" DEBFULLNAME="${DEBFULLNAME:-Local Builder}" \
    dch --local +vitovt "Add the patches from packaging/neon/ of the maliit-keyboard fork."
dpkg-buildpackage -b -us -uc

cat <<EOF

Build completed. Packages:
$(ls -1 "$session"/*.deb)

Install (only the packages that are installed now):
  cd "$session"
  sudo apt install ./maliit-framework_*.deb ./libmaliit-plugins2_*.deb ./maliit-framework-dev_*.deb

Stop apt from replacing them with a newer neon build:
  sudo apt-mark hold maliit-framework libmaliit-plugins2 maliit-framework-dev

Back to the repository version:
  sudo apt-mark unhold maliit-framework libmaliit-plugins2 maliit-framework-dev
  sudo apt install --reinstall --allow-downgrades maliit-framework=$version libmaliit-plugins2=$version maliit-framework-dev=$version
EOF
