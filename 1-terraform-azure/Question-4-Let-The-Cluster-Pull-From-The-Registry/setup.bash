#!/usr/bin/env bash
# ============================================================================
#  setup.bash — Terraform Q4: Let the Cluster Pull from the Registry
# ============================================================================
#  1. Checks that the Azure CLI and Terraform are installed and that you are
#     logged in.
#  2. Copies a starting configuration (resource group, registry and cluster)
#     into your work folder, and writes terraform.tfvars. Giving the cluster
#     permission to pull images is the exercise.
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

RG="$(lab_rg tf04)"
WORK="$(lab_workdir tf04)"

echo "======================================================"
echo " Terraform Q4 — Let the Cluster Pull from the Registry"
echo "======================================================"
lab_preflight
lab_preflight_tools terraform
ACR="$(lab_acr_name tf04)"
lab_copy_starter "$SCRIPT_DIR/starter" "$WORK"

# Write terraform.tfvars: the values Terraform uses for this question's variables.
cat > "$WORK/terraform.tfvars" <<EOF
location = "$LAB_LOCATION"
acr_name = "$ACR"
EOF
echo "  [OK] Wrote $WORK/terraform.tfvars"

echo "------------------------------------------------------"
echo " Work folder     : $WORK"
echo " Resource group  : $RG"
echo " Registry name   : $ACR"
echo " Cluster name    : aks-tf04"
echo "------------------------------------------------------"
echo " Next:  cd $WORK"
echo " Read problem.md, then solve the task. Check with:  ./validate.bash"
echo "======================================================"
