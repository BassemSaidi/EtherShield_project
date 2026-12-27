#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../blockchain"
forge build
forge test
