# variables.tf

variable "vm_count" {
  description = "The number of prototype VMs to deploy."
  type        = number
  default     = 3 
}

variable "cores" {
  description = "The number of virtual CPU cores for each VM."
  type        = number
  default     = 1 
}

variable "memory" {
  description = "The amount of RAM memory in megabytes (MB)."
  type        = number
  default     = 4096 
}

variable "vm_name_prefix" {
  description = "The base name for the prototype VM."
  type        = string
  # Include a default so it doesn't fail if you forget the tfvars file
  default     = "prototype" 
}

variable "nic" {
  description = "which nic 0 or 1"
  type        = string
  # Include a default so it doesn't fail if you forget the tfvars file
  default     = "vmbr0" 
}