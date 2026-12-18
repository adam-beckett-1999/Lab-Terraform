# Proxmox homelab

Terraform/OpenTofu configuration for my Proxmox cluster, using the
[bpg/proxmox](https://registry.terraform.io/providers/bpg/proxmox/latest)
provider.

## What this configuration manages

This environment uses the
[bpg/proxmox](https://registry.terraform.io/providers/bpg/proxmox/latest)
provider to create full clones from existing Proxmox VM templates.

The VM list is defined by the `proxmox_vms` map. The environment passes each
entry to the reusable `terraform/modules/proxmox_vm` module, which applies the
requested CPU, memory, clone, network, and lifecycle settings.

The example configuration creates one VM:

| Name             | VMID | Template            | Node                | CPU                 | Memory |
| ---------------- | ---- | ------------------- | ------------------- | ------------------- | ------ |
| VM-DEB-DOCKER-01 | 210  | Debian 13 (VMID 1000) | LAB-PROXMOX-HV-01 | 2 sockets x 4 cores | 8192 MB |

The example uses DHCP and leaves the VM stopped. The Ubuntu 26.04 template is
VMID 1002 and can be selected by setting `template_vmid = 1002`.

## Requirements

- Terraform 1.6+ or OpenTofu 1.6+
- A Proxmox VE API endpoint
- A Proxmox API token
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
4. Review the `proxmox_vms` entries. Use unique VM names and VMIDs.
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
non-sensitive output. The environment creates no VMs until `proxmox_vms` is
provided.

## Configuring VMs

Each entry in `proxmox_vms` uses the following shape:

```hcl
proxmox_vms = {
  "VM-DEB-DOCKER-01" = {
    name          = "VM-DEB-DOCKER-01"
    vm_id         = 210
    template_vmid = 1000
    node_name     = "LAB-PROXMOX-HV-01"
    cpu_cores     = 4
    cpu_sockets   = 2
    memory_mb     = 8192
    ipv4_address  = "dhcp"
    started       = false
  }
}
```

| Setting | Purpose |
| --- | --- |
| `name` | VM name and DNS-compatible name |
| `vm_id` | Unique VMID for the new VM |
| `template_vmid` | Existing template VMID, such as 1000 or 1002 |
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
| `clone_datastore_id` | Optional datastore for the full clone |
| `clone_full` | Full clone (`true`) or linked clone (`false`) |
| `clone_retries` | Clone retry count |

The module creates a full clone by default. It preserves template settings that
are not explicitly managed. For example, if `network_bridge` is omitted, the
module does not add a new network device and the clone retains the template's
existing network configuration.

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
the configuration, usually `main`.

### 2. Create a variable group

Create a Variable Group for this environment. Semaphore injects variable-group
values as environment variables. Terraform input variables must use the
`TF_VAR_` prefix.

Create these keys:

| Semaphore key                  | Value |
| ------------------------------ | ----- |
| `TF_VAR_proxmox_endpoint`      | `https://proxmox.example.com:8006/` |
| `TF_VAR_proxmox_api_token`     | `terraform@pve!provider=secret` |
| `TF_VAR_proxmox_insecure`      | `false` |
| `TF_VAR_proxmox_vms`           | JSON string containing the VM map |

Store `TF_VAR_proxmox_api_token` in the Variable Group's **Secrets** tab.
`TF_VAR_proxmox_vms` contains infrastructure settings and can remain a regular
variable, but it can be a secret if your policy requires it.

For `TF_VAR_proxmox_vms`, enter a JSON object as the value:

```json
{
  "VM-DEB-DOCKER-01": {
    "name": "VM-DEB-DOCKER-01",
    "vm_id": 210,
    "template_vmid": 1000,
    "node_name": "LAB-PROXMOX-HV-01",
    "cpu_cores": 4,
    "cpu_sockets": 2,
    "memory_mb": 8192,
    "ipv4_address": "dhcp",
    "started": false
  }
}
```

Terraform parses the JSON string into the `map(object(...))` variable. Optional
object fields use their defaults when omitted.

Do not put real credentials or a real `terraform.tfvars` file in the repository.
The example file is for local use only.

### 3. Create a Terraform task template

In **Task Templates**, create a new template and configure:

- **Name:** `Proxmox homelab`
- **App:** Terraform or OpenTofu
- **Repository:** the repository added above
- **Branch:** the branch containing the configuration
- **Playbook / Script filename:** `terraform/environments/proxmox/homelab`
- **Variable Group:** the Variable Group created above
- **Inventory:** leave empty unless you intentionally use a Terraform workspace

The playbook filename is the environment directory, not a `.tf` file. Semaphore
changes to that directory before running Terraform, so the provider lock file
and configuration are discovered automatically.

Semaphore runs `terraform init` automatically before each task.

### 4. Run a plan

Start a task from the template and enable **Plan**. This runs a plan without
applying changes.

Review the task log for:

- Provider initialization errors
- Authentication or TLS errors
- Missing template VMIDs
- VMID conflicts
- Unexpected VM additions, changes, or deletions

If the plan is successful, the output should include the planned clone for
`VM-DEB-DOCKER-01` and no unexpected resources.

### 5. Apply the deployment

Start another task and leave **Plan** disabled. Semaphore runs Terraform apply
and waits for confirmation unless **Auto Approve** is enabled.

Use the confirmation prompt for normal deployments. Enable **Auto Approve**
only for a controlled, repeatable workflow where the plan has already been
reviewed.

After apply, check the task log and the Proxmox UI. The VM should exist on
`LAB-PROXMOX-HV-01` with VMID 210.

### Updating the VM set

1. Edit `proxmox_vms` in the repository or in the Semaphore Variable Group.
2. Run a plan task.
3. Review the plan.
4. Apply the change.

Changing a VM's `vm_id`, `template_vmid`, or `node_name` may replace the VM.
Changing CPU, memory, tags, description, or other in-place settings normally
updates the existing VM. Review the plan before applying.

To remove a VM, remove its entry from `proxmox_vms` and apply. Terraform will
destroy the VM represented by that entry.

### Workspaces

Semaphore supports Terraform workspaces, but workspace-specific variables are
not supported. If the same template is used for multiple environments, keep
the environment-specific `TF_VAR_proxmox_vms` values in separate Variable
Groups or separate task templates.

## State

This environment has no backend configured, so Terraform uses local state.
That is suitable for local validation but not a reliable deployment model in
Semaphore because task runners may have ephemeral workspaces.

Before managing real infrastructure, configure a persistent remote backend
such as S3-compatible storage, Azure Storage, or Terraform Cloud. Add the
backend block to `versions.tf` or a dedicated `backend.tf`, then provide
backend credentials through Semaphore's secrets.

Keep backend state encrypted and restrict access to it. If migrating existing
local state, run `terraform init -migrate-state` once using the backend
credentials.

Semaphore's built-in HTTP backend is available in its Pro edition. Otherwise,
use an external backend supported by Terraform/OpenTofu.
