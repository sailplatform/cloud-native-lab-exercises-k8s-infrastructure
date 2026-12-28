#!/usr/bin/env bash
# ============================================================================
#  lab-config.sh — shared settings for the Provisioning Kubernetes
#  Infrastructure with Terraform lab
# ============================================================================
#  Every setup.bash, validate.bash and cleanup.bash sources this file. That way
#  all scripts of a question agree on WHERE your resources are and WHAT they
#  are called.
#
#  This is YOUR file. The most common change is the region. If Azure says a
#  size is not available, change LAB_LOCATION to another region, for example
#  westus2, westus3, eastus2 or southcentralus. setup.bash writes the region
#  into each question's terraform.tfvars file.
#
#  You can also change a value for one run only, without editing this file:
#      LAB_LOCATION=westus3 ./setup.bash
# ============================================================================

# Azure region for all lab resources.
export LAB_LOCATION="${LAB_LOCATION:-centralus}"

# Every resource group this lab creates starts with this prefix.
export LAB_RG_PREFIX="${LAB_RG_PREFIX:-lab-k8sinfra}"

# Size of each AKS node: 2 vCPUs and 8 GB RAM, small and cheap.
export LAB_AKS_VM_SIZE="${LAB_AKS_VM_SIZE:-Standard_B2s_v2}"

# Your Terraform files go in a work folder per question, outside this repo.
export LAB_WORK_ROOT="${LAB_WORK_ROOT:-$HOME/lab-work}"
export LAB_TOPIC="k8s-infra"

# Resource-group name for a question, from its short slug.
#   lab_rg tf01   ->   lab-k8sinfra-tf01-rg
lab_rg() {
  echo "${LAB_RG_PREFIX}-$1-rg"
}

# Work folder for a question.
#   lab_workdir tf01   ->   ~/lab-work/k8s-infra-tf01
lab_workdir() {
  echo "${LAB_WORK_ROOT}/${LAB_TOPIC}-$1"
}

# Container registry name for a question. Registry names must be unique in
# all of Azure, so they end with 8 characters made from your subscription ID.
#   lab_acr_name tf02   ->   acrtf02 + 8 characters
lab_acr_name() {
  echo "acr$1$(lab_suffix)"
}

# Shared helpers for the scripts (preflight, PASS/FAIL checks).
# shellcheck source=lab-lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lab-lib.sh"
