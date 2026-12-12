#!/usr/bin/env bash
set -euo pipefail

# Compare the PR's merge result with its first parent (the tested base).
base=$1
candidate=$2
git diff --exit-code "$base" "$candidate" -- . ':(exclude)flake.lock'
test "$(git ls-tree "$candidate" -- flake.lock | cut -d' ' -f1)" = 100644

# Keep the source, channel, input graph and all other lock fields unchanged.
git show "$base:flake.lock" "$candidate:flake.lock" | jq -es '
  def without_pin: del(.nodes.nixpkgs.locked | .rev, .narHash, .lastModified);
  length == 2 and (.[0] | without_pin) == (.[1] | without_pin) and
  (.[0].nodes.nixpkgs.locked as $old | .[1].nodes.nixpkgs.locked |
    .rev != $old.rev and (.rev | test("^[0-9a-f]{40}$")) and
    (.narHash | test("^sha256-[A-Za-z0-9+/]{43}=$")) and
    (.lastModified | type == "number") and .lastModified > $old.lastModified)
'
