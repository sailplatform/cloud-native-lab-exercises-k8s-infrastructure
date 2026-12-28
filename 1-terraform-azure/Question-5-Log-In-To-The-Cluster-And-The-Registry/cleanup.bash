#!/usr/bin/env bash
# ============================================================================
#  cleanup.bash — Terraform Q5: Log In to the Cluster and the Registry
# ============================================================================
#  Deletes this question's resource group (with everything in it) and its
#  work folder. Run ./setup.bash to start again from a clean state.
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

RG="$(lab_rg tf05)"
WORK="$(lab_workdir tf05)"

echo "Cleaning up Terraform Q5..."
ACR="$(lab_acr_name tf05)"
lab_delete_kube_context aks-tf05
lab_delete_image "$ACR.azurecr.io/aks-helloworld:v1"
lab_delete_rg "$RG"
lab_delete_workdir "$WORK"
