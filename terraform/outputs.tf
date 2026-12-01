
# Resource Group Name

output "resource_group_name" {
  description = "Name of the Azure Resource Group"
  value       = azurerm_resource_group.rg.name
}


# Virtual Machine Name

output "vm_name" {
  description = "Name of the Azure Linux VM"
  value       = azurerm_linux_virtual_machine.vm.name
}


# VM Public IP Address

output "vm_public_ip" {
  description = "Public IP address of the Linux VM"
  value       = azurerm_public_ip.pip.ip_address
}


# VM Private IP Address

output "vm_private_ip" {
  description = "Private IP address of the Linux VM"
  value       = azurerm_network_interface.nic.private_ip_address
}


# Virtual Network Name

output "vnet_name" {
  description = "Name of the Virtual Network"
  value       = azurerm_virtual_network.vnet.name
}


# Subnet Name

output "subnet_name" {
  description = "Name of the Subnet"
  value       = azurerm_subnet.subnet.name
}
