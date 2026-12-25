#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
[[ $(uname -s) == Darwin ]] || { echo 'Requires macOS' >&2; exit 1; }
version=$(node -p "require('./package.json').version")
out="artifacts/local-$version"
[[ ! -e "$out" ]] || { echo "Move the existing $out before rebuilding." >&2; exit 1; }
export RUSTFLAGS="--remap-path-prefix=$HOME=/home/demo --remap-path-prefix=$PWD=/project --remap-path-prefix=$(pwd -P)=/project"
export CARGO_TARGET_X86_64_PC_WINDOWS_GNU_LINKER=x86_64-w64-mingw32-gcc
pnpm install --frozen-lockfile
pnpm check:desktop
pnpm test
for cpu in aarch64 x86_64; do
  pnpm tauri build --ci --target "$cpu-apple-darwin" --bundles app,dmg -- --locked
done
pnpm tauri build --ci --target x86_64-pc-windows-gnu --bundles nsis -- --locked
bash scripts/stage-local.sh
