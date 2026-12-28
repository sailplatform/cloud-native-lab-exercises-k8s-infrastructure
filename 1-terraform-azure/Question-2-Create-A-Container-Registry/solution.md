# Solution — Question 2: Create a Container Registry

Read this only after you tried the task yourself. The code at the end matters least. What
matters is the thinking before it. When you finish reading, close this file and solve the
task again on your own.

---

## Step 1 — Turn the problem into a checklist

First, read what you were given:

```bash
cd ~/lab-work/k8s-infra-tf02
ls
cat main.tf variables.tf terraform.tfvars
```

| Words in the problem | What it means for you |
|----------------------|-----------------------|
| a private registry in Azure | an `azurerm_container_registry` resource |
| the name comes from a variable | `variable "acr_name"` in `variables.tf`, used as `var.acr_name` |
| setup wrote `terraform.tfvars` | Terraform reads that file and fills in the variable |
| cheapest tier | `sku = "Basic"` |
| admin user turned off | `admin_enabled = false` |
| an output with the address | `output "acr_login_server"` |

---

## Step 2 — Decide what must happen first

1. **Declare** the variable, so Terraform knows `acr_name` exists.
2. **Add** the registry resource that uses it.
3. **Add** the output.
4. `terraform init`, `plan`, `apply`.

Why is the admin user turned off? It is one shared password for the whole registry. Later,
the cluster gets its **own** permission to pull images, and you log in with your **own**
Azure account. Nobody needs a shared password.

---

## Step 3 — Find the right page in the docs

- The registry: <https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/container_registry>
- Variables: <https://developer.hashicorp.com/terraform/language/values/variables>
- Outputs: <https://developer.hashicorp.com/terraform/language/values/outputs>

On the registry page, the **Attributes Reference** lists what you can read back after
creation. `login_server` is the one you need for the output.

---

## Step 4 — Use `--help` to pick only what you need

```bash
terraform output -help
```

| My need | Command |
|---------|---------|
| print all outputs | `terraform output` |
| print one value, without quotes | `terraform output -raw acr_login_server` |

---

## Step 5 — Build it step by step

**5a. Declare the variable.** Add this to `variables.tf`:

```hcl
variable "acr_name" {
  description = "Name of the container registry. Must be unique in all of Azure."
  type        = string
}
```

There is no `default`. The value comes from `terraform.tfvars`, which Terraform reads
automatically.

**5b. Add the registry.** Replace the `# TODO` line in `main.tf`. Start from the **Example
Usage** block on the docs page, then change it to match your checklist:

```hcl
resource "azurerm_container_registry" "acr" {
  name                = var.acr_name
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  sku                 = "Basic"
  admin_enabled       = false
}
```

`azurerm_resource_group.lab.name` is a **reference** to the resource group in the same
file. It does two jobs: you type the name only once, and Terraform knows it must create the
group **before** the registry.

**5c. Add the output.** Create `outputs.tf`:

```hcl
output "acr_login_server" {
  description = "The registry's address, used in image names"
  value       = azurerm_container_registry.acr.login_server
}
```

**5d. Create it**

```bash
terraform init
terraform plan
terraform apply
```

---

## Step 6 — Check the result yourself

```bash
terraform output -raw acr_login_server
az acr show --name "$(terraform output -raw acr_login_server | cut -d. -f1)" \
  --query "{sku:sku.name, admin:adminUserEnabled}"
```

Then run the validator from the question folder:

```bash
./validate.bash
```

---

## Step 7 — When something goes wrong

| What you see | What it means | What to do |
|--------------|---------------|------------|
| `Reference to undeclared input variable` | `var.acr_name` is used but not declared | Add the `variable "acr_name"` block |
| `Value for undeclared variable` (a warning) | `terraform.tfvars` sets a variable you haven't declared yet | Declare it |
| `The registry name … is already in use` | Someone else has this name | Use the name `setup.bash` wrote. Never type a short name like `myregistry` |
| `alpha numeric characters only` | Registry names can't contain `-` | Use the name from `terraform.tfvars` |

---

## Cheat sheet

| Goal | Code or command |
|------|-----------------|
| Declare a variable | `variable "name" { type = string }` |
| Use a variable | `var.name` |
| Set its value | `name = "value"` in `terraform.tfvars` |
| Refer to another resource | `<type>.<name>.<attribute>` |
| Print an output | `terraform output -raw <name>` |

**What to remember:** values that change between people or environments go in variables. The
code stays the same for everyone.

---

**Now close this file.** Run `./cleanup.bash` and `./setup.bash`, then solve the task again
on your own until `./validate.bash` passes.
