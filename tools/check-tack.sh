#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
temporary_dir="$(mktemp -d)"
trap 'rm -rf "$temporary_dir"' EXIT

tack --version
rom --version
fish --version
for tool in starship mcfly fzf zoxide fd eza jq blood; do
  command -v "$tool"
done
test "$MCFLY_FUZZY" = 2
test "$MCFLY_KEY_SCHEME" = vim

cd "$temporary_dir"
tack init
cmp .tack/default.nix "$root/.tack/default.nix"
tack add tack-src "github:manic-systems/tack?rev=779c0d56500d702f23d5b0e015b3d6f3a06d4614" --fetch
jq -e '.["tack-src"] | .rev == "779c0d56500d702f23d5b0e015b3d6f3a06d4614" and (.narHash | startswith("sha256-"))' .tack/pins.lock.json
