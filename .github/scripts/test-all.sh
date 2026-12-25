#!/usr/bin/env bash
# Builds and tests every Foundry project in the repository (lib/ folders excluded).
FORGE_STD_VERSION=v1.18.0
OZ_VERSION=v5.4.0

cd "$(dirname "$0")/../.." || exit 1
cache=$(mktemp -d)

fetch() { # name url version
  if [ ! -d "$cache/$1" ]; then
    git -c advice.detachedHead=false clone -q --depth 1 --branch "$3" "$2" "$cache/$1" || exit 1
  fi
}

projects=()
while IFS= read -r -d '' toml; do
  projects+=("$(dirname "$toml")")
done < <(find . -name foundry.toml -not -path '*/lib/*' -print0 | sort -z)

if [ "${#projects[@]}" -eq 0 ]; then
  echo "NO FOUNDRY PROJECT FOUND: nothing was tested."
  exit 0
fi

failed=()
for dir in "${projects[@]}"; do
  echo "=================================================="
  echo "PROJECT: $dir"
  echo "=================================================="
  mkdir -p "$dir/lib"
  if [ ! -d "$dir/lib/forge-std/src" ]; then
    fetch forge-std https://github.com/foundry-rs/forge-std "$FORGE_STD_VERSION"
    rm -rf "$dir/lib/forge-std"
    cp -r "$cache/forge-std" "$dir/lib/forge-std"
  fi
  if [ ! -d "$dir/lib/openzeppelin-contracts/contracts" ]; then
    fetch openzeppelin https://github.com/OpenZeppelin/openzeppelin-contracts "$OZ_VERSION"
    rm -rf "$dir/lib/openzeppelin-contracts"
    cp -r "$cache/openzeppelin" "$dir/lib/openzeppelin-contracts"
  fi
  (cd "$dir" && forge build && forge test -vv) || failed+=("$dir")
done

echo "=================================================="
echo "Projects tested: ${#projects[@]}, failed: ${#failed[@]}"
if [ "${#failed[@]}" -gt 0 ]; then
  printf 'FAILED: %s\n' "${failed[@]}"
  exit 1
fi
