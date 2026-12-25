#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(node -p "require('./package.json').version")
out="artifacts/local-$version"
target="${CARGO_TARGET_DIR:-src-tauri/target}"
windows="${WINDOWS_TARGET_DIR:-$target}/x86_64-pc-windows-gnu/release"
mkdir -p artifacts
stage=$(mktemp -d artifacts/stage.XXXXXX)
trap 'rm -rf "$stage"' EXIT
for cpu in arm64 x86_64; do
  arch=x64
  triple=x86_64
  if [[ $cpu == arm64 ]]; then arch=aarch64; triple=aarch64; fi
  bundle="$target/$triple-apple-darwin/release/bundle"
  app="$bundle/macos/BytePet.app"
  cmp LICENSE "$app/Contents/Resources/LICENSE.txt"
  [[ $(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist") == "$version" ]]
  lipo "$app/Contents/MacOS/bytepet" -verify_arch "$cpu"
  codesign --verify --strict --deep "$app"
  dmg="$bundle/dmg/BytePet_${version}_$arch.dmg"
  hdiutil verify "$dmg"
  cp "$dmg" "$stage/BytePet_${version}_$cpu.dmg"
done
cmp LICENSE "$windows/LICENSE.txt"
file "$windows/bytepet.exe" | grep -q 'PE32+.*x86-64'
exe="BytePet_${version}_x64-setup.exe"
test -s "$windows/bundle/nsis/$exe"
cp "$windows/bundle/nsis/$exe" "$stage/"
(cd "$stage" && shasum -a 256 *.dmg *.exe > SHA256SUMS.txt && shasum -a 256 -c SHA256SUMS.txt)
[[ ! -e "$out" ]] || { echo "Refusing to overwrite $out" >&2; exit 1; }
mv "$stage" "$out"
echo "Staged $out. Verify native startup on each platform before publishing."
