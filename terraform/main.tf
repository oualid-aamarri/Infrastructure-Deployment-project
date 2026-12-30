terraform {
  required_providers {
    libvirt = {
      source  = "dmacvicar/libvirt"
      version = "0.8.1"
    }
  }
}

# Configure the libvirt provider for host 1
provider "libvirt" {
  uri = "qemu:///system"
}

# Configure the libvirt provider for host 2 (remote)
provider "libvirt" {
  alias = "remote"
  uri   = "qemu+ssh://${var.host2_user}@${var.host2_ip}/system?keyfile=${pathexpand(var.host2_ssh_private_key_path)}"
}

# Cloud-init disk for local VMs
resource "libvirt_cloudinit_disk" "cloudinit" {
  count = var.vm_count
  name  = "cloudinit-${count.index}.iso"
  pool  = "default"
  user_data = templatefile("${path.module}/cloud_init.cfg", {
    ssh_key = trimspace(file(pathexpand(var.vm_ssh_public_key_path)))
  })
}

# Cloud-init disk for remote VMs
resource "libvirt_cloudinit_disk" "cloudinit_remote" {
  provider = libvirt.remote
  count    = var.vm_count
  name     = "cloudinit-${count.index}.iso"
  pool     = "default"
  user_data = templatefile("${path.module}/cloud_init.cfg", {
    ssh_key = trimspace(file(pathexpand(var.vm_ssh_public_key_path)))
  })
}

# Create base volume for local VMs
resource "libvirt_volume" "ubuntu_base_local" {
  name   = "ubuntu-base-local"
  pool   = "default"
  source = var.ubuntu_image_url
  format = "qcow2"
}

# Create resized volumes for local VMs
resource "libvirt_volume" "ubuntu_volume_local" {
  count          = var.vm_count
  name           = "ubuntu-volume-local-${count.index}"
  base_volume_id = libvirt_volume.ubuntu_base_local.id
  pool           = "default"
  size           = 10 * 1024 * 1024 * 1024 # 10 GiB
}
# Create volumes for remote VMs
resource "libvirt_volume" "ubuntu_base_remote" {
  provider = libvirt.remote
  name     = "ubuntu-base-remote"
  pool     = "default"
  source   = var.ubuntu_image_url
  format   = "qcow2"
}

resource "libvirt_volume" "ubuntu_volume_remote" {
  provider       = libvirt.remote
  count          = var.vm_count
  name           = "ubuntu-volume-remote-${count.index}"
  base_volume_id = libvirt_volume.ubuntu_base_remote.id
  pool           = "default"
  size           = 10 * 1024 * 1024 * 1024 # 10 GiB
}

# Create local VMs
resource "libvirt_domain" "vm_local" {
  count  = var.vm_count
  name   = "spark-node-local-${count.index}"
  memory = "2048"
  vcpu   = 1

  network_interface {
    network_name   = var.local_network_name
    wait_for_lease = true
  }

  disk {
    volume_id = libvirt_volume.ubuntu_volume_local[count.index].id
  }

  cloudinit = libvirt_cloudinit_disk.cloudinit[count.index].id

  console {
    type        = "pty"
    target_port = "0"
    target_type = "serial"
  }
}

# Create remote VMs
resource "libvirt_domain" "vm_remote" {
  provider = libvirt.remote
  count    = var.vm_count
  name     = "spark-node-remote-${count.index}"
  memory   = "2048"
  vcpu     = 1

  network_interface {
    network_name   = var.remote_network_name
    wait_for_lease = true
  }


  disk {
    volume_id = libvirt_volume.ubuntu_volume_remote[count.index].id
  }

  cloudinit = libvirt_cloudinit_disk.cloudinit_remote[count.index].id

  console {
    type        = "pty"
    target_port = "0"
    target_type = "serial"
  }
}
