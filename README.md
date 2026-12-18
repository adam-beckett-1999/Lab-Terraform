# Lab-Terraform

Terraform/OpenTofu configuration for infrastructure in my homelab.

## Repository structure

```text
terraform/
  environments/
    proxmox/
      homelab/             # Proxmox cluster configuration
  modules/                 # Reusable modules for future infrastructure
```

Each environment is an independent Terraform root module. This keeps provider
versions, variables, state, and deployment settings isolated and lets Semaphore
target a specific directory.

Add another provider or infrastructure domain under
`terraform/environments/<domain>/<environment>`. Put reusable resources in
`terraform/modules/<module>` and call them from an environment.

## Environments

The current environments are:

- [Proxmox homelab](terraform/environments/proxmox/homelab/README.md)

Each environment has its own README for provider-specific requirements,
authentication, local setup, and deployment details.

## Semaphore UI setup

Semaphore runs Terraform/OpenTofu from a repository directory and performs
`terraform init` automatically. Create a Terraform task template with:

- **Repository:** this Git repository
- **App:** Terraform or OpenTofu
- **Playbook / Script filename:** the environment directory, for example
  `terraform/environments/<domain>/<environment>`
- **Branch:** the branch containing the environment
- **Inventory:** the Terraform workspace, if you use workspaces
- **Variable Group:** a group containing the environment variables

For Terraform variables, Semaphore variable-group keys must use the `TF_VAR_`
prefix. Store credentials in the group's **Secrets** tab. Environment-specific
variable names and values are documented in that environment's README.

The template's working directory is the environment directory selected above,
so the provider lock file and configuration are discovered automatically.

### State and Semaphore

An environment without a backend uses local state. That is suitable for local
validation but not a reliable deployment model in Semaphore because task
runners may have ephemeral workspaces.

Before managing real infrastructure, configure a persistent remote backend
for the environment, such as S3-compatible storage, Azure Storage, or Terraform
Cloud. Add the backend block to `versions.tf` or a dedicated `backend.tf`,
then provide backend credentials through Semaphore's secrets. Keep backend
state encrypted and restrict access to it.

Semaphore's built-in HTTP backend is available in its Pro edition. Otherwise,
use an external backend supported by Terraform/OpenTofu.
