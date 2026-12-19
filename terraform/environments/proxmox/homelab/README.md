# Proxmox homelab

Terraform/OpenTofu configuration for my Proxmox cluster, using the
[bpg/proxmox](https://registry.terraform.io/providers/bpg/proxmox/latest)
provider.

## What this configuration manages

This environment uses the
[bpg/proxmox](https://registry.terraform.io/providers/bpg/proxmox/latest)
provider to create full clones from existing Proxmox VM templates.

The environment passes each VM definition to the reusable
`terraform/modules/proxmox_vm` module, which applies the requested CPU, memory,
clone, network, and lifecycle settings.

## Requirements

- Terraform 1.6+ or OpenTofu 1.6+
- A Proxmox VE API endpoint
- A Proxmox API token
- Python 3 for the SMBIOS preflight program
- Existing Proxmox templates with the VMIDs listed in `proxmox_vms`
- Permission to clone VMs and manage the selected node and datastore

The provider requires Proxmox VE 9.x. Proxmox VE 8.x works with limitations,
and 7.x is not supported.

## Local setup and deployment

From this directory:

```sh
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`:

1. Replace the endpoint placeholder.
2. Replace the API token placeholder.
3. Set `proxmox_insecure = true` only if the endpoint uses a trusted
   self-signed certificate.
4. Review the committed VM definitions. Use unique VM names and VMIDs.
5. Uncomment optional settings as needed.

The `.tfvars` file is ignored by Git. Never commit real credentials.

Initialize and validate:

```sh
terraform init
terraform fmt -check
terraform validate
```

Review the deployment:

```sh
terraform plan
```

If the plan is correct, deploy:

```sh
terraform apply
```

Terraform will ask for confirmation unless you pass `-auto-approve`.

The `proxmox_version` data source reads the cluster version and produces a
non-sensitive output.

## Configuring VMs

Each entry in `local.proxmox_vms` uses the following generic shape:

```hcl
locals {
  proxmox_vms = {
    "<vm-key>" = {
      name          = "<vm-name>"
      vm_id         = <vmid>
      template_vmid = <template-vmid>
      node_name     = "<proxmox-node-name>"
      cpu_cores     = <cpu-cores>
      cpu_sockets   = <cpu-sockets>
      memory_mb     = <memory-mb>
      ipv4_address  = "dhcp"
      started       = false
    }
  }
}
```

| Setting | Purpose |
| --- | --- |
| `name` | VM name and DNS-compatible name |
| `vm_id` | Unique VMID for the new VM |
| `template_vmid` | Existing template VMID |
| `node_name` | Proxmox node that hosts the VM |
| `cpu_cores` | CPU cores per socket |
| `cpu_sockets` | Number of CPU sockets |
| `memory_mb` | Dedicated memory in MB |
| `ipv4_address` | `dhcp` or a static IPv4 address with CIDR prefix |
| `started` | Start the VM after creation |
| `description` | Optional VM description |
| `tags` | Optional list of VM tags |
| `on_boot` | Start the VM when the Proxmox node boots |
| `agent_enabled` | Enable the QEMU guest agent |
| `network_bridge` | Optional bridge, such as `vmbr0` |
| `datastore_id` | Datastore for the cloned VM and primary disk |
| `disk_size_gb` | Target size in GB for the primary `scsi0` disk |
| `cloud_init_datastore_id` | Datastore for the cloud-init disk |
| `ipv4_gateway` | IPv4 gateway for static cloud-init networking |
| `cloud_init_dns_domain` | DNS search domain |
| `cloud_init_dns_servers` | DNS servers |
| `cloud_init_username` | Username created by cloud-init |
| `cloud_init_password` | Optional sensitive password created by cloud-init |
| `cloud_init_ssh_keys` | SSH public keys added by cloud-init |
| `cloud_init_upgrade` | Upgrade packages during first boot |
| `clone_full` | Full clone (`true`) or linked clone (`false`) |
| `clone_retries` | Clone retry count |

The module creates a full clone by default. It preserves template settings that
are not explicitly managed. For example, if `network_bridge` is omitted, the
module does not add a new network device and the clone retains the template's
existing network configuration.

Before refreshing the VM resources, Terraform calls the Proxmox API to clear
inherited SMBIOS text fields on existing clones. The cleanup uses
`proxmox_api_token` when set, or `PROXMOX_VE_API_TOKEN` as a fallback. The API
token must have permission to update the configured VMIDs. The cleanup ignores
VMs that do not exist yet.

The provider's VM-list data source identifies configured VMIDs that already
exist. Terraform automatically imports those VMs into the current state before
planning. Existing VMs are managed without a clone block, while missing VMIDs
use the clone block and are created from their configured templates. This
makes deployment safe when the local state is reset but the VMs already exist.

Static IPv4 examples:

```hcl
ipv4_address = "10.0.20.52/24"
```

The static address is written through cloud-init. The template must support
cloud-init and the network must have a suitable gateway and DNS configuration
for the selected address.

## Authentication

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

## TLS

TLS certificate verification is enabled by default. Set `proxmox_insecure`
to `true` only when the endpoint uses a self-signed certificate in a trusted
development environment.

## Semaphore UI setup

This guide assumes a Semaphore project already exists and that its runner can
reach the Proxmox API endpoint.

### 1. Add the repository

In the Semaphore project, add this Git repository. Use the branch that contains
the configuration, usually `main`. After pushing VM changes, refresh the
repository in Semaphore before starting a task.

### 2. Create a variable group

Create a Variable Group for this environment. In the Variable Group's
**Variables** tab, put the Terraform credential keys in the **Environment
variables** section.

Terraform input variables must use the `TF_VAR_` prefix. Semaphore's
**Environment variables** section exports them to Terraform. VM definitions
are supplied by the repository configuration.

Create these keys:

| Semaphore key                  | Value |
| ------------------------------ | ----- |
| `TF_VAR_proxmox_endpoint`      | `https://proxmox.example.com:8006/` |
| `TF_VAR_proxmox_api_token`     | `terraform@pve!provider=secret` |
| `TF_VAR_proxmox_insecure`      | `false`; use `true` only for a trusted test endpoint with a self-signed certificate |
| `TF_VAR_cloud_init_password`   | Optional cloud-init password |

Store `TF_VAR_proxmox_api_token` in the Variable Group's **Secrets** tab.
Store `TF_VAR_cloud_init_password` in the **Secrets** tab when a cloud-init
password is needed. It is passed to every VM that enables a user account.
The VM map is not a Semaphore variable. Set
`TF_VAR_proxmox_insecure=false` for a certificate that validates for the
endpoint URL. For a trusted test endpoint with a self-signed certificate,
set it to `true` to bypass certificate verification. Never use insecure TLS
for a production endpoint.

Do not put real credentials or a real `terraform.tfvars` file in the repository.
The example file is for local use only.

### 3. Create a Terraform task template

In **Task Templates**, create a new template and configure:

- **Name:** `Proxmox homelab`
- **App:** Terraform or OpenTofu
- **Repository:** the repository added above
- **Branch:** `main` or another branch containing the environment configuration
- **Playbook / Script filename:** `terraform/environments/proxmox/homelab`
- **Variable Group:** the Variable Group created above
- **Inventory:** leave empty unless you intentionally use a Terraform workspace

The playbook filename is the environment directory, not a `.tf` file. Semaphore
changes to that directory before running Terraform, so the provider lock file
and configuration are discovered automatically.

Semaphore runs `terraform init` automatically before each task. It also
initializes the local `proxmox_vm` module from the relative path in `main.tf`.

### 4. Run a plan

Start a task from the template and enable **Plan**. This runs a plan without
applying changes.

Review the task log for:

- Provider initialization errors
- Authentication errors
- TLS certificate validation errors
- Missing template VMIDs
- VMID conflicts
- Unexpected VM additions, changes, or deletions

If the endpoint certificate does not validate, confirm that
`TF_VAR_proxmox_insecure` is set to `true` only for the trusted test endpoint.
For production, configure a certificate whose hostname or IP subject
alternative name matches the endpoint and keep the value `false`.

If the plan is successful, verify that it contains only the expected VM
additions, changes, or imports.

### 5. Apply the deployment

Start another task and leave **Plan** disabled. Semaphore runs Terraform apply
and waits for confirmation unless **Auto Approve** is enabled.

Use the confirmation prompt for normal deployments. Enable **Auto Approve**
only for a controlled, repeatable workflow where the plan has already been
reviewed.

After apply, check the task log and the Proxmox UI for the configured VMs.

### Updating the VM set

1. Edit the committed VM definitions.
2. Run a plan task.
3. Review the plan.
4. Apply the change.

Changing a VM's `vm_id`, `template_vmid`, or `node_name` may replace the VM.
Changing CPU, memory, tags, description, or other in-place settings normally
updates the existing VM. Review the plan before applying.

To remove a VM, remove its entry from `local.proxmox_vms` and apply. Terraform
will destroy the VM represented by that entry.

### Workspaces

Semaphore supports Terraform workspaces. Because VM definitions are committed
to the repository, use separate environment directories or branches when
different workspaces require different VM sets.

## State

This environment has no backend configured, so Terraform uses local state.
The automatic import workflow reconstructs state for configured VMs that
already exist, so a reset local state does not cause Terraform to delete and
recreate them. Terraform still needs a persistent state store for reliable
multi-run workflows, drift detection, and safe concurrent deployments.

If you later configure a remote backend, keep state encrypted and restrict
access to it. Semaphore's built-in HTTP backend is available in its Pro edition;
otherwise, use an external backend supported by Terraform/OpenTofu.
