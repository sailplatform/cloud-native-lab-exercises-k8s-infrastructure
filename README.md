# Provisioning Kubernetes Infrastructure with Terraform

> **Topic:** Describe Azure infrastructure as code with Terraform: a container registry, a
> two-node AKS cluster, the permission between them, and the logins you need to use them.
> Orchestrating Workloads on Kubernetes, Lab 1 of 5.

This lab is a safe place to practice. Each question is a short, realistic task. You get a
script that checks your work and a full solution that shows how an expert thinks. Nothing
here is graded. Make mistakes here, so you don't make them later in the graded project.

**Start with the lab primer in SAIL():** Provisioning Kubernetes Infrastructure with
Terraform (Lab Primer). It explains the ideas behind these tasks.

**Offline and quick reference:**

- [`k8s-infra-lab.pdf`](k8s-infra-lab.pdf): the whole lab. Part 1 has the problems, Part 2
  the solutions, and Part 3 the practice exercises.
- [`k8s-infra-cheatsheet.pdf`](k8s-infra-cheatsheet.pdf): the commands and code this lab
  uses, on one or two pages.

## Before you start

- The course **jumpbox**: one Ubuntu 26.04 LTS VM that you use for every lab. Set it up once
  with the course's Lab Environment Setup primer. This lab needs the **Azure CLI** (logged in)
  and **Docker** on it. You install **Terraform** and **kubectl** in this lab.
- This repo, cloned on the jumpbox:

  ```bash
  git clone https://github.com/sailplatform/cloud-native-lab-exercises-k8s-infrastructure.git
  cd cloud-native-lab-exercises-k8s-infrastructure
  ```

> **Lab resources cost money.** Questions 3, 4 and 5 create an AKS cluster with two VMs. Run
> `./cleanup.bash` as soon as you finish a question, and stop your jumpbox at the end of each
> day.

## How to work on a question

Every question has its own folder:

| File | What it is |
|------|------------|
| `setup.bash` | Checks your tools and prepares the starting state. |
| `problem.md` | The task and the exact requirements. |
| `validate.bash` | Checks your work and prints PASS or FAIL for each requirement. |
| `solution.md` | How an expert solves the task, step by step. |
| `cleanup.bash` | Deletes the question's resource group and work folder. |
| `starter/` | Questions 2–5: the Terraform files you start from. |

The learning loop:

1. Run `./setup.bash`, read `problem.md`, and **try to solve it yourself**.
2. Check with `./validate.bash`.
3. **Stuck?** Read `solution.md`.
4. **Then solve it on your own:** close the solution, run `./cleanup.bash` and `./setup.bash`,
   and do the task again until `./validate.bash` passes without help.
5. Run `./cleanup.bash`.

After the worked questions, do the **practice exercises** in the `practice/` folder. They have
no scripts and no solutions.

## Where your work goes

Each question has its own **resource group** in Azure, for example `lab-k8sinfra-tf01-rg`, and
its own **work folder** on the jumpbox for your Terraform files, for example
`~/lab-work/k8s-infra-tf01`. `setup.bash` prints both. Terraform's state stays in the work
folder, never in this repo.

Shared settings are in [`lab-config.sh`](lab-config.sh). The most important one is the region,
`LAB_LOCATION` (default `centralus`). If Azure says a VM size is not available, change it
there and run `./setup.bash` again.

## Questions

### [`1-terraform-azure/`](1-terraform-azure/) — Terraform

| # | Question | What you practice |
|---|----------|-------------------|
| 1 | [Install Terraform and Create a Resource Group](1-terraform-azure/Question-1-Install-Terraform-And-Create-A-Resource-Group/problem.md) | Installing Terraform, providers, `init`, `plan`, `apply`, state |
| 2 | [Create a Container Registry](1-terraform-azure/Question-2-Create-A-Container-Registry/problem.md) | Variables, `terraform.tfvars`, references, outputs |
| 3 | [Create a Two-Node AKS Cluster](1-terraform-azure/Question-3-Create-A-Two-Node-AKS-Cluster/problem.md) | Node pools, managed identity, reading the docs' required arguments |
| 4 | [Let the Cluster Pull from the Registry](1-terraform-azure/Question-4-Let-The-Cluster-Pull-From-The-Registry/problem.md) | Role assignments, the kubelet identity, least privilege |
| 5 | [Log In to the Cluster and the Registry](1-terraform-azure/Question-5-Log-In-To-The-Cluster-And-The-Registry/problem.md) | kubectl, kubeconfig contexts, `az acr login`, pushing an image, running it |

Plus [5 practice exercises](1-terraform-azure/practice/exercises.md).

**Next lab:** Running Workloads on Kubernetes, where you build images of FastAPI apps, push
them to your registry and deploy them to your cluster.
