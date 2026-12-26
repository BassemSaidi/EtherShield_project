#!/usr/bin/env bash
# Installe les dépendances aux versions épinglées. Ne remplace rien d'existant.
set -euo pipefail
cd "$(dirname "$0")/../blockchain"
mkdir -p lib
get() { # nom, tag, url
  if [ -e "lib/$1" ]; then echo "lib/$1 déjà présent : conservé"; return; fi
  git -c advice.detachedHead=false clone -q --depth 1 --branch "$2" "$3" "lib/$1"
  echo "lib/$1 installé ($2)"
}
get forge-std v1.18.0 https://github.com/foundry-rs/forge-std &
get openzeppelin-contracts v5.4.0 https://github.com/OpenZeppelin/openzeppelin-contracts &
wait
[ -e lib/forge-std/src/Test.sol ] && [ -e lib/openzeppelin-contracts/contracts/access/AccessControl.sol ] \
  || { echo "Dépendances incomplètes : vérifier la connexion puis relancer" >&2; exit 1; }
forge build
