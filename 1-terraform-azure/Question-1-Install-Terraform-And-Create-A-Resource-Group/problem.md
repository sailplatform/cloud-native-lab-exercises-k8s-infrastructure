# Question 1 — Install Terraform and Create a Resource Group

## Scenario

Your team wants to run the Banking API on Kubernetes in Azure. Until now, people created
Azure resources by hand, and no two environments were the same. The team has decided to
describe all infrastructure **as code**, with **Terraform**, so anyone can create the same
environment with one command. As the first step, **install Terraform on your jumpbox and use
it to create a resource group**.

Nothing has been created for you. `setup.bash` only makes an empty work folder.

## Requirements

You are done when all of these are true:

| # | Requirement | Value |
|---|-------------|-------|
| 1 | **Terraform** is installed on your jumpbox | version 1.17 or newer |
| 2 | Your configuration is in this **file** | `~/lab-work/k8s-infra-tf01/main.tf` |
| 3 | Terraform uses the **azurerm provider**, version 5 | `version = "~> 5.0"` |
| 4 | **Terraform** created the resource group | it is in Terraform's state |
| 5 | The **resource group** exists in Azure | `lab-k8sinfra-tf01-rg` |
| 6 | It is in this **region** | `centralus` |
| 7 | It has this **tag** | `course = cloud-native` |

> **Work folder:** `~/lab-work/k8s-infra-tf01`. `setup.bash` prints it.

## How to work on this question

1. Go into this folder and prepare the question:

   ```bash
   ./setup.bash
   ```

2. **Try to solve it yourself.** Use the Terraform and azurerm docs.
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
