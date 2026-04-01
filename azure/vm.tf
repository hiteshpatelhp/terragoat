resource "azurerm_virtual_network" "main" {
  name                = "terragoat-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.terragoat.location
  resource_group_name = azurerm_resource_group.terragoat.name
}

resource "azurerm_subnet" "main" {
  name                 = "internal"
  resource_group_name  = azurerm_resource_group.terragoat.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "vm_pip" {
  name                = "terragoat-pip"
  location            = azurerm_resource_group.terragoat.location
  resource_group_name = azurerm_resource_group.terragoat.name
  allocation_method   = "Dynamic"
}

# VULN: NSG allows all inbound traffic (CKV_AZURE_9 / CKV_AZURE_10)
resource "azurerm_network_security_group" "open" {
  name                = "terragoat-nsg"
  location            = azurerm_resource_group.terragoat.location
  resource_group_name = azurerm_resource_group.terragoat.name

  security_rule {
    name                       = "AllowAllInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_interface" "main" {
  name                = "terragoat-nic"
  location            = azurerm_resource_group.terragoat.location
  resource_group_name = azurerm_resource_group.terragoat.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.main.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm_pip.id
  }
}

# VULN: VM with password auth and no disk encryption (CKV_AZURE_50)
resource "azurerm_linux_virtual_machine" "insecure" {
  name                            = "terragoat-vm"
  resource_group_name             = azurerm_resource_group.terragoat.name
  location                        = azurerm_resource_group.terragoat.location
  size                            = "Standard_B1s"
  admin_username                  = "adminuser"
  # VULN: password auth enabled instead of SSH keys only (CKV_AZURE_149)
  disable_password_authentication = false
  admin_password                  = "P@ssw0rd1234!"

  network_interface_ids = [azurerm_network_interface.main.id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    # VULN: disk encryption type not set to CMEK
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "UbuntuServer"
    sku       = "18.04-LTS"
    version   = "latest"
  }
}
