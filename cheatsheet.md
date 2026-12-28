---
title: "Provisioning Kubernetes Infrastructure with Terraform — Cheat Sheet"
---

## Terraform workflow

| Goal | Command |
|------|---------|
| Download the providers | `terraform init` |
| Check the files | `terraform validate` |
| Fix the layout of the files | `terraform fmt` |
| See what will change | `terraform plan` |
| Make the change | `terraform apply` |
| Delete everything in the configuration | `terraform destroy` |
| List what Terraform manages | `terraform state list` |
| Print one output | `terraform output -raw <name>` |

## Terraform language

| Goal | Code |
|------|------|
| Pin the provider | `azurerm = { source = "hashicorp/azurerm", version = "~> 5.0" }` |
| Set up the provider | `provider "azurerm" { features {} }` |
| Declare a variable | `variable "acr_name" { type = string }` |
| Use a variable | `var.acr_name` |
| Set its value | `acr_name = "..."` in `terraform.tfvars` |
| Refer to another resource | `azurerm_resource_group.lab.name` |
| Declare an output | `output "x" { value = ... }` |

## Azure resources (azurerm 5)

| Resource | Key settings |
|----------|--------------|
| `azurerm_resource_group` | `name`, `location`, `tags` |
| `azurerm_container_registry` | `name`, `sku = "Basic"`, `admin_enabled = false` |
| `azurerm_kubernetes_cluster` | `dns_prefix`, `default_node_pool { name, node_count, vm_size }`, `node_provisioning_profile { mode = "Manual" }`, `identity { type = "SystemAssigned" }` |
| `azurerm_role_assignment` | `scope`, `role_definition_name = "AcrPull"`, `principal_id = ...kubelet_identity[0].object_id` |

## Log in and use

| Goal | Command |
|------|---------|
| Install kubectl | `sudo az aks install-cli` |
| Log in to a cluster | `az aks get-credentials -g <rg> -n <cluster>` |
| Switch clusters | `kubectl config use-context <name>` |
| Log in to a registry | `az acr login -n <registry>` |
| Copy an image to the registry | `docker tag <src> <acr>.azurecr.io/<repo>:<tag>` then `docker push` |
| Run an image | `kubectl create deployment <name> --image=<image>` |
| Reach it from the jumpbox | `kubectl port-forward deployment/<name> 8080:<port>` |

## Lab scripts

| Goal | Command |
|------|---------|
| Prepare a question | `./setup.bash` |
| Check your work | `./validate.bash` |
| Delete a question's resource group and work folder | `./cleanup.bash` |
