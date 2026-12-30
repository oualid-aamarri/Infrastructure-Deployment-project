variable "host2_ip" {
  description = "IP address of the second host"
  type        = string
}

variable "host2_user" {
  description = "Username for the second host"
  type        = string
}

variable "vm_count" {
  description = "Number of VMs per host"
  type        = number
  default     = 2
}

variable "host2_ssh_private_key_path" {
  description = "Path to an existing SSH private key for the remote libvirt host (never commit it)"
  type        = string
  default     = "~/.ssh/id_ed25519"
}

variable "vm_ssh_public_key_path" {
  description = "Path to the public key authorized on the lab VMs"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "local_network_name" {
  description = "Existing libvirt network on the local host"
  type        = string
  default     = "default"
}

variable "remote_network_name" {
  description = "Existing libvirt network on the remote host"
  type        = string
  default     = "default2"
}

variable "ubuntu_image_url" {
  description = "Ubuntu amd64 cloud image; the original lab used Ubuntu 20.04"
  type        = string
  default     = "https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
}
