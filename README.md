# Two-Host Apache Spark Infrastructure Lab

**Infrastructure as Code · Configuration management · Distributed computing**

A personal engineering lab demonstrating how to provision virtual machines across two physical Linux hosts with Terraform and libvirt, bootstrap them with cloud-init, and configure a standalone Apache Spark cluster with Ansible.

This is a self-hosted virtualization project, not an AWS or managed Kubernetes deployment.

## Architecture

```mermaid
flowchart TD
    T[Terraform control host] --> L[Local libvirt / QEMU]
    T -->|SSH| R[Remote libvirt / QEMU]
    L --> M[Spark master VM]
    L --> W1[Local worker VM]
    R --> W2[Remote worker VM]
    R --> W3[Remote worker VM]
    A[Ansible control host] --> M
    A --> W1
    A --> W2
    A --> W3
    W1 --> M
    W2 --> M
    W3 --> M
```

With the default configuration, each host runs two Ubuntu VMs (2 GiB RAM, 1 vCPU and a 10 GiB virtual disk per VM). The example inventory assigns one master and three workers; Terraform's outputs provide the VM names and addresses for inventory configuration.

## What this project demonstrates

- **Terraform:** provider aliases, counted resources, reusable variables, cloud-init templates and network outputs for a two-host deployment.
- **cloud-init:** consistent VM bootstrap using SSH public-key authentication, a locked user password and disabled direct root access.
- **Ansible:** Java and Spark installation, role-specific settings, startup, dataset distribution and result retrieval.
- **Spark:** standalone master/worker architecture and a Java WordCount sample for exercising basic distributed processing.

## Repository layout

| Path | Purpose |
| --- | --- |
| `terraform/main.tf` | Local and remote libvirt resources |
| `terraform/variables.tf` | Configurable host, SSH and network settings |
| `terraform/cloud_init.cfg` | Key-only VM initialization template |
| `terraform/terraform.tfvars.example` | Sanitized local settings example |
| `ansible/inventory.example.yml` | Sample master and worker inventory |
| `ansible/spark_setup.yml` | Spark installation and sample workload |
| `ansible/templates/` | Role-specific Spark settings |
| `ansible/files/` | Original sample JAR and dataset |

## Prerequisites

- Two compatible **Linux x86_64** hosts with KVM/QEMU and libvirt. The Terraform control host must have access to local libvirt.
- A running storage pool named `default` on each host, and pre-created libvirt networks with DHCP (defaults: `default` locally and `default2` remotely).
- Routing between these networks: the Ansible control host must reach every VM over SSH, and Spark master/worker/driver processes must communicate across hosts. Isolated NAT networks alone do not provide this cross-host reachability. Restrict service access to the trusted lab network.
- Terraform with the locked libvirt provider (0.8.1), Ansible, and an existing SSH key pair. The remote host SSH user needs permission to operate libvirt; verify host keys out of band.
- Internet access for the Ubuntu image, apt packages and Apache Spark archive.

## Run the lab

1. Generate a dedicated lab key if needed, configure remote access and confirm the public key corresponds to the private key the Ansible controller will use.

2. Prepare and review infrastructure configuration on the control host:

   ```bash
   cd terraform
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars to match your own hosts, keys and networks.
   terraform init
   terraform fmt -check
   terraform validate
   terraform plan -out=lab.tfplan
   # Review the plan before creating any resources.
   terraform apply lab.tfplan
   terraform output
   ```

3. Configure the inventory using the actual output addresses. The example uses documentation-only IPs and will not work unchanged. The SSH public/private key paths should match your chosen lab key. Verify each VM's SSH host key before first connection; do not disable host-key checking.

   ```bash
   cd ../ansible
   cp inventory.example.yml inventory.yml
   # Edit inventory.yml; adjust the master/worker lists to your VM count.
   ansible-inventory -i inventory.yml --graph
   ansible-playbook -i inventory.yml spark_setup.yml --syntax-check
   ansible all -i inventory.yml -m ping
   ansible-playbook -i inventory.yml spark_setup.yml
   ```

4. Verify the cluster from the trusted lab network: check the master UI on port 8080, worker registration, successful Spark submission and collected files in `ansible/result/<vm-name>/`. The bundled WordCount JAR is an original compiled lab artifact; source code is not included. The sample uses per-node local files, not a distributed storage system. For repeat runs and multi-node workloads, verify output placement and use shared or distributed storage for a more robust pipeline.

5. When finished, review the destroy plan before removing only the resources created for this disposable lab:

   ```bash
   cd ../terraform
   terraform plan -destroy
   terraform destroy
   ```

## Validation

The cleanup was checked with Terraform 1.10.5 (`fmt -check` and `validate`, with the provider initialized in an isolated validation copy), Ansible Core (`--syntax-check` and inventory graph), and YAML parsing of the rendered key-only cloud-init template. No live infrastructure was created or contacted.

## Security and reproducibility

- Local state, backups, plan files, provider binaries, machine-specific inventory and variable values are excluded from Git. Keep the provider dependency lock file.
- Never commit private keys, passwords, production state or real infrastructure addresses. Store any active state securely and restrict its access.
- Use SSH keys; do not expose Spark services publicly. The archived Spark version is retained to document the lab, not a recommendation for production use.
- The default image is Ubuntu 22.04; the historical lab used 20.04. A new deployment and Spark end-to-end execution on the updated configuration have not been verified. This is a learning project and not a production reference architecture.
