# Lab-Terraform

Terraform/OpenTofu configuration for infrastructure in my homelab.

## Repository structure

```text
terraform/
  environments/
    proxmox/
      homelab/             # Proxmox cluster configuration
  modules/
    proxmox_vm/            # Reusable full-clone VM module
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

The Proxmox homelab environment uses a persistent S3 backend. Its
`backend.hcl.example` file documents AWS and S3-compatible settings. Copy it
to `backend.hcl`, set the bucket and state key, and provide credentials through
environment variables or Semaphore secrets.

The environment README includes the bucket, locking, migration, and Semaphore
setup guide. Keep backend state encrypted and restrict access to it.
