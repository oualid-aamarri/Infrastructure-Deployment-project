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
