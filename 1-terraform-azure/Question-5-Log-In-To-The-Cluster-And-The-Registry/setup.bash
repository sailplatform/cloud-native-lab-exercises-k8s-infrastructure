#!/usr/bin/env bash
# ============================================================================
#  setup.bash — Terraform Q5: Log In to the Cluster and the Registry
# ============================================================================
#  1. Checks that the Azure CLI, Terraform and Docker are installed and that
#     you are logged in.
#  2. Copies a complete configuration (resource group, registry, cluster and
#     AcrPull permission) into your work folder and runs terraform apply.
#     This takes about 5-10 minutes. Logging in and using the cluster and the
#     registry is the exercise.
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

RG="$(lab_rg tf05)"
WORK="$(lab_workdir tf05)"

echo "======================================================"
echo " Terraform Q5 — Log In to the Cluster and the Registry"
echo "======================================================"
lab_preflight
lab_preflight_tools terraform docker
ACR="$(lab_acr_name tf05)"
lab_copy_starter "$SCRIPT_DIR/starter" "$WORK"

# Write terraform.tfvars: the values Terraform uses for this question's variables.
cat > "$WORK/terraform.tfvars" <<EOF
location = "$LAB_LOCATION"
acr_name = "$ACR"
EOF
echo "  [OK] Wrote $WORK/terraform.tfvars"

echo "  Creating the registry and the cluster with Terraform. This takes about 5-10 minutes..."
if ! terraform -chdir="$WORK" init -input=false >/dev/null; then
  echo "  [X] terraform init failed. Read the error above."
  exit 1
fi
if ! terraform -chdir="$WORK" apply -input=false -auto-approve >/dev/null; then
  echo "  [X] terraform apply failed. Read the error above, then run ./setup.bash again."
  exit 1
fi
echo "  [OK] Registry $ACR and cluster aks-tf05 are ready."

echo "------------------------------------------------------"
echo " Work folder     : $WORK"
echo " Resource group  : $RG"
echo " Registry name   : $ACR"
echo " Cluster name    : aks-tf05"
echo "------------------------------------------------------"
echo " Next:  cd $WORK"
echo " Read problem.md, then solve the task. Check with:  ./validate.bash"
echo "======================================================"
