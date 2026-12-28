#!/usr/bin/env bash
# ============================================================================
#  setup.bash — Terraform Q1: Install Terraform and Create a Resource Group
# ============================================================================
#  1. Checks that the Azure CLI is installed and that you are logged in.
#  2. Creates an empty work folder. Installing Terraform and writing the
#     configuration is the exercise.
#  3. Prints the names that validate.bash will check.
# ============================================================================
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Find lab-config.sh in this folder or a parent folder, and load it.
find_config() {
  local dir="$SCRIPT_DIR"
  while [[ "$dir" != "/" ]]; do
    if [[ -f "$dir/lab-config.sh" ]]; then echo "$dir/lab-config.sh"; return 0; fi
    dir="$(dirname "$dir")"
  done
  return 1
}
CONFIG="$(find_config)" || { echo "ERROR: could not find lab-config.sh" >&2; exit 1; }
# shellcheck source=/dev/null
source "$CONFIG"

RG="$(lab_rg tf01)"
WORK="$(lab_workdir tf01)"

echo "======================================================"
echo " Terraform Q1 — Install Terraform and Create a Resource Group"
echo "======================================================"
lab_preflight

mkdir -p "$WORK"
echo "  [OK] Work folder ready: $WORK (empty: writing the configuration is your task)"
if command -v terraform >/dev/null 2>&1; then
  echo "  [OK] Terraform is already installed: $(terraform version | head -1)"
else
  echo "  [i] Terraform is not installed yet. Installing it is part of this task."
fi

echo "------------------------------------------------------"
echo " Work folder     : $WORK"
echo " Resource group  : $RG"
echo "------------------------------------------------------"
echo " Next:  cd $WORK"
echo " Read problem.md, then solve the task. Check with:  ./validate.bash"
echo "======================================================"
