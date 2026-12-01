#!/usr/bin/env bash
# Uruchamia wszystkie zadania po kolei: sudo bash Część2_ZadanieDomowe/scripts/run-all.sh
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"

bash "$DIR/01-setup.sh"
bash "$DIR/02-users.sh"
bash "$DIR/verify.sh"
bash "$DIR/03-explore.sh"
