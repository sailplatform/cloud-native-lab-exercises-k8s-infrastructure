# Question 2 — Create a Container Registry

## Scenario

Kubernetes doesn't build images. It downloads them from a **container registry**. Your team
needs a private registry in Azure, an **Azure Container Registry** (ACR), for the Banking
API's images. Registry names must be unique in all of Azure, so the name must not be typed
into the code: it comes from a **variable**. As the developer, **add the registry to the
Terraform configuration**.

`setup.bash` copies a starting configuration into your work folder. It already creates the
resource group. `setup.bash` also writes `terraform.tfvars` with your registry's name.

## Requirements

You are done when all of these are true:

| # | Requirement | Value |
|---|-------------|-------|
| 1 | Your configuration declares a **variable** for the name | `acr_name` |
| 2 | **Terraform** created the registry | `azurerm_container_registry.acr` is in the state |
| 3 | The **registry** exists in the resource group | the name in `terraform.tfvars`, in `lab-k8sinfra-tf02-rg` |
| 4 | It uses the cheapest **tier** | `Basic` |
| 5 | The shared **admin user** is turned off | `admin_enabled = false` |
| 6 | An **output** prints the registry's address | `acr_login_server` = `<name>.azurecr.io` |

> **Work folder:** `~/lab-work/k8s-infra-tf02`. `setup.bash` prints it, and your registry's
> name.

## How to work on this question

1. Go into this folder and prepare the question:

   ```bash
   ./setup.bash
   ```

2. **Try to solve it yourself.** Read the starting files first.
3. Check your work:

   ```bash
   ./validate.bash
   ```

4. **Stuck?** Read [`solution.md`](solution.md). It shows how an expert thinks through
   this task.
5. **Then do it on your own.** Close the solution, start again from a clean state, and
   solve the task without help until `./validate.bash` passes:

   ```bash
   ./cleanup.bash
   ./setup.bash
   ```

## Clean up

When you finish, delete this question's resource group and work folder:

```bash
./cleanup.bash
```
