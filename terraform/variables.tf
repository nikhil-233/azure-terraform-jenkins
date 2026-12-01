variable "resource_group_name" {
  type    = string
  default = "rg-jenkins-vm"
}

variable "location" {
  type    = string
  default = "Central India"
}

variable "vm_name" {
  type    = string
  default = "dev-linux-vm"
}

variable "vm_size" {
  type    = string
  default = "Standard_B1s"
}

variable "admin_username" {
  type    = string
  default = "azureadmin"
}

variable "admin_password" {
  type      = string
  sensitive = true
}

variable "admin_cidr" {
  type        = string
  description = "Your trusted public IP in CIDR notation"
}
