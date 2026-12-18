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

## Proxmox homelab environment

The current environment is
[`terraform/environments/proxmox/homelab`](terraform/environments/proxmox/homelab)
and uses the
[bpg/proxmox](https://registry.terraform.io/providers/bpg/proxmox/latest)
provider.

Requirements:

- Terraform 1.6+ or OpenTofu 1.6+
- A Proxmox VE API endpoint
- A Proxmox API token

The provider requires Proxmox VE 9.x. Proxmox VE 8.x works with limitations,
and 7.x is not supported.

### Local setup

From the environment directory:

```sh
cd terraform/environments/proxmox/homelab
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform fmt -check
terraform validate
terraform plan
```

Replace the endpoint and token placeholders in `terraform.tfvars`. The file is
ignored by Git. Keep credentials out of source control.

The `proxmox_version` data source reads the cluster version and produces a
non-sensitive output. No infrastructure is created by the current
configuration.

### Authentication

The example file uses API-token authentication. Alternatively, set the
provider's standard environment variable:

```sh
export PROXMOX_VE_API_TOKEN='terraform@pve!provider=replace-with-your-secret'
```

When using environment-variable authentication, leave `proxmox_api_token`
unset in `terraform.tfvars`. The provider also supports
`PROXMOX_VE_ENDPOINT`, but this environment requires `proxmox_endpoint` to
make configuration explicit.

The token should be scoped to the resources you intend to manage. Provider
documentation lists required privileges and operations that may need
username/password or SSH access.

### TLS

TLS certificate verification is enabled by default. Set `proxmox_insecure`
to `true` only when the endpoint uses a self-signed certificate in a trusted
development environment.

## Semaphore UI setup

Semaphore runs Terraform/OpenTofu from a repository directory and performs
`terraform init` automatically. Create a Terraform task template with:

- **Repository:** this Git repository
- **App:** Terraform or OpenTofu
- **Playbook / Script filename:** `terraform/environments/proxmox/homelab`
- **Branch:** the branch containing the environment
- **Inventory:** the Terraform workspace, if you use workspaces
- **Variable Group:** a group containing the environment variables

For Terraform variables, Semaphore variable-group keys must use the `TF_VAR_`
prefix. Store credentials in the group's **Secrets** tab:

| Semaphore secret key          | Terraform variable       |
| ----------------------------- | ------------------------ |
| `TF_VAR_proxmox_endpoint`     | `var.proxmox_endpoint`   |
| `TF_VAR_proxmox_api_token`    | `var.proxmox_api_token`  |
| `TF_VAR_proxmox_insecure`     | `var.proxmox_insecure`   |

`TF_VAR_proxmox_insecure` is optional; omit it to keep TLS verification enabled.
Do not put real credentials in `terraform.tfvars` in the repository.

The template's working directory is the environment directory selected above,
so the provider lock file and configuration are discovered automatically.

### State and Semaphore

The current environment has no backend configured, so Terraform uses local
state. That is suitable for local validation but not a reliable deployment
model in Semaphore because task runners may have ephemeral workspaces.

Before managing real infrastructure, configure a persistent remote backend
for this environment, such as S3-compatible storage, Azure Storage, or
Terraform Cloud. Add the backend block to `versions.tf` or a dedicated
`backend.tf`, then provide backend credentials through Semaphore's secrets.
Keep backend state encrypted and restrict access to it.

Semaphore's built-in HTTP backend is available in its Pro edition. Otherwise,
use an external backend supported by Terraform/OpenTofu.
