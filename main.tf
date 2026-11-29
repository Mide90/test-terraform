resource "azurerm_resource_group" "core" {
  name     = "rg-core-network-prod"
  location = "East US"
}

resource "azurerm_resource_group" "rg_networking" {
  name     = "rg-enterprise-network-prod"
  location = "East US"
}


# 1. Create the Core Virtual Network
resource "azurerm_virtual_network" "vnet_prod" {
  name                = "vnet-enterprise-prod"
  address_space       = ["10.200.0.0/16"]
  location            = azurerm_resource_group.rg_networking.location
  resource_group_name = azurerm_resource_group.rg_networking.name
}

# 2. Create a Dedicated Web-Tier Subnet
resource "azurerm_subnet" "subnet_web" {
  name                 = "snet-web-production"
  resource_group_name  = azurerm_resource_group.rg_networking.name
  virtual_network_name = azurerm_virtual_network.vnet_prod.name
  address_prefixes     = ["10.200.1.0/24"]
}

# 3. Create Network Security Group (NSG)
resource "azurerm_network_security_group" "nsg_web" {
  name                = "nsg-web-tier-prod"
  location            = azurerm_resource_group.rg_networking.location
  resource_group_name = azurerm_resource_group.rg_networking.name

  security_rule {
    name                       = "AllowHTTPSInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "DenyAllInbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# 4. Explicit Subnet to NSG Association
resource "azurerm_subnet_network_security_group_association" "web_nsg_assoc" {
  subnet_id                 = azurerm_subnet.subnet_web.id
  network_security_group_id = azurerm_network_security_group.nsg_web.id
}


# 1. Create a Root Enterprise Management Group
resource "azurerm_management_group" "parent_mg" {
  name         = "mg-enterprise-root"
  display_name = "Enterprise Core Governance"
}

# 2. Create a Child Management Group for Workloads
resource "azurerm_management_group" "child_mg" {
  name                       = "mg-workloads-prod"
  display_name               = "Production Workloads"
  parent_management_group_id = azurerm_management_group.parent_mg.id
}

# 3. Define a Custom Least-Privilege RBAC Role for Network Troubleshooting
resource "azurerm_role_definition" "network_troubleshooter" {
  name        = "Custom-Network-Troubleshooter"
  scope       = azurerm_management_group.parent_mg.id
  description = "Allows viewing network topologies and running packet captures without modification rights."

  permissions {
    actions = [
      "Microsoft.Network/virtualNetworks/read",
      "Microsoft.Network/virtualNetworks/subnets/read",
      "Microsoft.Network/networkSecurityGroups/read",
      "Microsoft.Support/*"
    ]
    not_actions = [
      "Microsoft.Network/virtualNetworks/write",
      "Microsoft.Network/virtualNetworks/delete"
    ]
  }

  assignable_scopes = [
    azurerm_management_group.parent_mg.id
  ]
}


module "hospital_vnet" {
  source              = "./modules/azure-vnet"
  resource_group_name = azurerm_resource_group.core.name
  location            = azurerm_resource_group.core.location
  vnet_name           = "vnet-hospital-core"
  address_space       = ["10.50.0.0/16"]
  subnet_name         = "snet-apps"
  subnet_prefix       = "10.50.1.0/24"
}