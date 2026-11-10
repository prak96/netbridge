
### Azure Instance - Windows

# Public IP ADDRESS for BASTION
resource "azurerm_public_ip" "BASTIONpublicIP" {
  allocation_method   = "Static"
  location            = var.vpn_location
  name                = "${local.my_tags.project}-${local.my_tags.usedBy}-bastionpublicIP"
  resource_group_name = azurerm_resource_group.my_rg.name
  sku_tier            = "Regional"
  sku                 = "Standard"

  tags = merge(local.my_tags, {
    "service" = "publicIP-bastion"
  })
}



# Azure VM NIC
resource "azurerm_network_interface" "win-vm-nic" {
  location            = azurerm_resource_group.my_rg.location
  name                = "${local.my_tags.project}-winvm-nic"
  resource_group_name = azurerm_resource_group.my_rg.name

  ip_configuration {
    name                          = "internal"
    private_ip_address_allocation = "Static"
    subnet_id                     = azurerm_subnet.subnet[0].id
    private_ip_address            = cidrhost(azurerm_subnet.subnet[0].address_prefixes[0], 8)
  }

  tags = merge(local.my_tags, {
    "service" = "NIC-${var.env_names[count.index]}"
  })
}


# Azure VM NIC
resource "azurerm_network_interface" "vmnic" {
  count = length(var.env_names) * 2 ## "var.env" = 3, therefore count = 3 * 2 = 6

  location            = azurerm_resource_group.my_rg.location
  name                = "${local.my_tags.project}-${var.env_names[floor(count.index / 2)]}-vm${count.index % 2 + 1}-nic"
  resource_group_name = azurerm_resource_group.my_rg.name
  ip_configuration {
    name                          = "internal"
    private_ip_address_allocation = "Static"

    subnet_id = azurerm_subnet.subnet[floor(count.index / 2)].id

    private_ip_address = cidrhost(azurerm_subnet.subnet[floor(count.index / 2)].address_prefixes[0], 8 + (count.index % 2))
  }

}



# Azure Availabililty Sets
resource "azurerm_availability_set" "vmAvailabilitySet" {
  count = length(var.env_names)

  location            = azurerm_resource_group.my_rg.location
  name                = "${local.my_tags.project}-availabilitySet-${var.env_names[count.index]}"
  resource_group_name = azurerm_resource_group.my_rg.name

  platform_fault_domain_count  = 2
  platform_update_domain_count = 5

  managed = "true"

  tags = merge(local.my_tags, {
    "service" = "availabilitySet-${var.env_names[count.index]}"
  })
}



# Azure VM
resource "azurerm_windows_virtual_machine" "win-vm" {
  count = length(var.env_names) * 2

  location = azurerm_resource_group.my_rg.location
  name     = "${var.env_names[floor(count.index / 2)]}-VM${count.index % 2 + 1}"
  network_interface_ids = [
    azurerm_network_interface.vmnic[count.index].id
  ]

  resource_group_name = azurerm_resource_group.my_rg.name
  size                = "Standard_B1ms"
  admin_username = var.win-username
  admin_password = var.win-password


  os_disk {
    name                 = "${var.env_names[floor(count.index / 2)]}-VM${count.index % 2 + 1}-OSdisk"
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb         = var.osDisk
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-datacenter-g2"
    version   = "latest"
  }




  tags = merge(local.my_tags, {
    "service" = "virtualMachine-${var.env_names[floor(count.index / 2)]}-VM${count.index % 2 + 1}"
    "os"      = "winServer2022"
  })

}







