#!/usr/bin/env bash
set -euo pipefail

nix flake check --no-update-lock-file
niri=$(nix build --no-update-lock-file --no-link --print-out-paths .#niri)/bin/niri
"$niri" validate -c resources/default-config.kdl
nix develop --no-update-lock-file --command cargo --version

# Exercise the host/flake boundary without a GPU. Load the host GBM driver
# with Niri's own libm first, as it would be when Niri opens the driver.
mesa=$(nix build --no-link --print-out-paths github:NixOS/nixpkgs/nixos-26.11#mesa)
driver="$mesa/lib/gbm/dri_gbm.so"
test -r "$driver"
loader=$(readelf -l "$niri" | sed -n 's/.*interpreter: \(.*\)\]/\1/p')
LD_BIND_NOW=1 "$loader" --preload "${loader%/*}/libm.so.6:$driver" "$niri" --version
