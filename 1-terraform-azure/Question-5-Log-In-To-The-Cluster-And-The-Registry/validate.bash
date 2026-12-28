#!/usr/bin/env bash
# ============================================================================
#  validate.bash — Terraform Q5: Log In to the Cluster and the Registry
# ============================================================================
#  Prints PASS or FAIL for each requirement in problem.md. The exit code is the
#  number of failed checks (0 = all passed).
#
#  This script only READS: Azure (az ... show), your Terraform state
#  (terraform state list, terraform output) and, in Q5, your cluster
#  (kubectl get). It never changes anything.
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

ACR="$(lab_acr_name tf05)"
AKS="aks-tf05"
LAB_KUBE_CONTEXT="aks-tf05"
IMAGE="$ACR.azurecr.io/aks-helloworld:v1"

echo "======================================================"
echo " Checking Terraform Q5: Log In to the Cluster and the Registry"
echo "   Registry: $ACR   Cluster: $AKS"
echo "======================================================"

has_context() { kubectl config get-contexts -o name 2>/dev/null | grep -qx "$LAB_KUBE_CONTEXT"; }
ready_nodes() {
  lab_kubectl get nodes --no-headers 2>/dev/null | awk '$2 == "Ready"' | wc -l | tr -d ' '
}

# 1. kubectl is installed
check "kubectl is installed" \
  command -v kubectl

# 2. Your kubeconfig knows the cluster
check "Your kubeconfig has the context $LAB_KUBE_CONTEXT (az aks get-credentials)" \
  has_context

# 3. You can reach the cluster
check_eq "kubectl sees 2 Ready nodes in $AKS" "2" \
  ready_nodes

# 4. The image is in your registry
check "Registry $ACR has the image aks-helloworld:v1" \
  bash -c "az acr repository show-tags --name '$ACR' --repository aks-helloworld -o tsv 2>/dev/null | grep -qx v1"

# 5. The deployment uses your registry
check_eq "Deployment hello (namespace default) runs $IMAGE" "$IMAGE" \
  lab_kubectl get deployment hello -n default -o jsonpath='{.spec.template.spec.containers[0].image}'

# 6. The cluster pulled the image
check_eq "Deployment hello has 1 ready replica (the cluster pulled the image)" "1" \
  lab_kubectl get deployment hello -n default -o jsonpath='{.status.readyReplicas}'

lab_summary
