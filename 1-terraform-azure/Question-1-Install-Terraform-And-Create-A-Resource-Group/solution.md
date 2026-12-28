# Solution — Question 1: Install Terraform and Create a Resource Group

Read this only after you tried the task yourself. The code at the end matters least. What
matters is the thinking before it. When you finish reading, close this file and solve the
task again on your own.

---

## Step 1 — Turn the problem into a checklist

| Words in the problem | What it means for you |
|----------------------|-----------------------|
| install Terraform | add HashiCorp's package repository, then `apt-get install terraform` |
| describe infrastructure as code | write a `.tf` file that says **what** you want |
| use the azurerm provider, version 5 | a `required_providers` block with `version = "~> 5.0"` |
| Terraform created it | run `terraform init`, then `terraform apply` |
| `lab-k8sinfra-tf01-rg`, `centralus`, tag | the three settings of one `azurerm_resource_group` |

---

## Step 2 — Decide what must happen first

1. **Install Terraform.** Nothing else works without it.
2. **Write `main.tf`.** It has three parts: which provider, how to set it up, and which
   resource to create.
3. **`terraform init`** downloads the provider named in the file.
4. **`terraform plan`** shows what Terraform will do. Read it before you change anything.
5. **`terraform apply`** creates the resource.

Terraform logs in to Azure with your Azure CLI login. Check that `az account show` works first.

---

## Step 3 — Find the right page in the docs

- Install Terraform: <https://developer.hashicorp.com/terraform/install> → **Linux** → **Ubuntu/Debian**
- The provider: <https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs>
- The resource: <https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group>

Each resource page starts with an **Example Usage** block. Experts copy it into their file,
then change the values to match their checklist.

---

## Step 4 — Use `--help` to pick only what you need

```bash
terraform -help
terraform apply -help
```

| My need | Command |
|---------|---------|
| download the provider | `terraform init` |
| see what will change | `terraform plan` |
| make the change | `terraform apply` |
| list what Terraform manages | `terraform state list` |

---

## Step 5 — Build it step by step

**5a. Install Terraform.** These commands add HashiCorp's package repository for Ubuntu 26.04
(`resolute`) and install Terraform:

```bash
wget -O- https://apt.releases.hashicorp.com/gpg \
  | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" \
  | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt-get update
sudo apt-get install -y terraform
terraform version
```

**5b. Write the configuration.** Go to the work folder and create `main.tf`:

```bash
cd ~/lab-work/k8s-infra-tf01
```

```hcl
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0"
    }
  }
}

# Uses the subscription you logged in to with "az login"
provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "lab" {
  name     = "lab-k8sinfra-tf01-rg"
  location = "centralus"
  tags = {
    course = "cloud-native"
  }
}
```

Read the parts:

- `required_providers` says which **provider** to download. A provider is a plug-in that
  knows how to talk to one platform, here Azure. `~> 5.0` means "any 5.x version".
- `provider "azurerm"` sets up the provider. `features {}` is required, even when it is empty.
- `resource "azurerm_resource_group" "lab"` describes one resource. The first label is the
  **type**, from the docs. The second, `lab`, is **your** name for it inside Terraform.

**5c. Create it**

```bash
terraform init
terraform plan
terraform apply
```

`terraform apply` shows the plan again and asks `Enter a value:`. Type `yes`.

---

## Step 6 — Check the result yourself

```bash
# What Terraform manages
terraform state list

# What Azure has
az group show --name lab-k8sinfra-tf01-rg --query "{location:location, tags:tags}"
```

Now run `terraform plan` again. It says **No changes**: Azure already matches your file.
This is what *declarative* means. You describe the end state, and Terraform works out the
steps.

Then run the validator from the question folder:

```bash
./validate.bash
```

---

## Step 7 — When something goes wrong

| What you see | What it means | What to do |
|--------------|---------------|------------|
| `terraform: command not found` | Terraform is not installed | Repeat step 5a, and read its output |
| `Could not retrieve the list of available versions for provider` | No internet, or a typo in `source` | The source is `hashicorp/azurerm` |
| `Inconsistent dependency lock file` | You changed the version after `init` | `terraform init -upgrade` |
| `building account: could not acquire access token` | You are not logged in to Azure | `az login --use-device-code` |
| `A resource with the ID … already exists` | The group was created outside Terraform | `./cleanup.bash`, wait a minute, then `./setup.bash` |

---

## Cheat sheet

| Goal | Command |
|------|---------|
| Download the providers | `terraform init` |
| See what will change | `terraform plan` |
| Make the change | `terraform apply` |
| List what Terraform manages | `terraform state list` |
| Fix the layout of your files | `terraform fmt` |

**What to remember:** always read the plan before you apply. It is your last chance to catch a
mistake.

---

**Now close this file.** Run `./cleanup.bash` and `./setup.bash`, then solve the task again
on your own until `./validate.bash` passes.
