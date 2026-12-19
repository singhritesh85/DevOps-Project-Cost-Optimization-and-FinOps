###############################################Create Azure Resource Group###############################################################

resource "azurerm_resource_group" "vnetconnection_rg" {
  name     = "${var.prefix}-rg"
  location = var.location
}

################################################Create VNet1#############################################################################

resource "azurerm_virtual_network" "vnet-1" {
  name                = "VNet1"
  resource_group_name = azurerm_resource_group.vnetconnection_rg.name
  location            = azurerm_resource_group.vnetconnection_rg.location
  address_space       = ["10.224.0.0/16"]
}

resource "azurerm_subnet" "vnet1_subnet" {
  name                 = "Subnet-1"
  resource_group_name  = azurerm_resource_group.vnetconnection_rg.name
  virtual_network_name = azurerm_virtual_network.vnet-1.name
  address_prefixes     = ["10.224.0.0/21"]
}

resource "azurerm_subnet" "vnet1_gtwsubnet" {
  name                 = "GatewaySubnet"
  resource_group_name  = azurerm_resource_group.vnetconnection_rg.name
  virtual_network_name = azurerm_virtual_network.vnet-1.name
  address_prefixes     = ["10.224.250.0/27"]
}

resource "azurerm_subnet" "mysql_flexible_server_subnet" {
  name                 = "${var.prefix}-mysql-flexible-server-subnet"
  resource_group_name  = azurerm_resource_group.vnetconnection_rg.name
  virtual_network_name = azurerm_virtual_network.vnet-1.name
  address_prefixes     = ["10.224.16.0/27"]
  service_endpoint {
    service = "Microsoft.Storage"
  }
  delegation {
    name = "mysql-delegation"
    service_delegation {
      name = "Microsoft.DBforMySQL/flexibleServers"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
      ]
    }
  }
}

resource "azurerm_subnet" "subnet_se" {
  name                 = "${var.prefix}-acr-subnet"
  resource_group_name  = azurerm_resource_group.vnetconnection_rg.name
  virtual_network_name = azurerm_virtual_network.vnet-1.name
  address_prefixes     = ["10.224.17.0/27"]
}

resource "azurerm_subnet" "agc_subnet" {
  name                 = "${var.prefix}-agc-subnet"
  resource_group_name  = azurerm_resource_group.vnetconnection_rg.name
  virtual_network_name = azurerm_virtual_network.vnet-1.name
  address_prefixes     = ["10.224.18.0/24"]

  delegation {
    name = "alb-delegation"
    service_delegation {
      name = "Microsoft.ServiceNetworking/trafficControllers"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
      ]
    }
  }
}

### NAT Gateway for predictable outbound egress and SNAT port scaling
resource "azurerm_public_ip" "nat_pip" {
  name                = "${var.prefix}-nat-pip"
  location            = azurerm_resource_group.vnetconnection_rg.location
  resource_group_name = azurerm_resource_group.vnetconnection_rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_nat_gateway" "aks_nat" {
  name                = "${var.prefix}-aks-natgw"
  location            = azurerm_resource_group.vnetconnection_rg.location
  resource_group_name = azurerm_resource_group.vnetconnection_rg.name
  sku_name            = "Standard"
}

resource "azurerm_nat_gateway_public_ip_association" "aks_nat_pip_assoc" {
  nat_gateway_id       = azurerm_nat_gateway.aks_nat.id
  public_ip_address_id = azurerm_public_ip.nat_pip.id
}

resource "azurerm_subnet_nat_gateway_association" "aks_subnet_nat_assoc" {
  subnet_id      = azurerm_subnet.vnet1_subnet.id
  nat_gateway_id = azurerm_nat_gateway.aks_nat.id
}

### Network Security Groups
resource "azurerm_network_security_group" "aks_nsg" {
  name                = "${var.prefix}-aks-nsg"
  location            = azurerm_resource_group.vnetconnection_rg.location
  resource_group_name = azurerm_resource_group.vnetconnection_rg.name
}

resource "azurerm_subnet_network_security_group_association" "aks_nsg_assoc" {
  subnet_id                 = azurerm_subnet.vnet1_subnet.id
  network_security_group_id = azurerm_network_security_group.aks_nsg.id
}

resource "azurerm_network_security_rule" "aks_allow_ssh_from_admin" {
  name                        = "Allow-SSH-From-Admin"
  priority                    = 200
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "*"
  destination_address_prefix  = azurerm_subnet.vnet1_subnet.address_prefixes[0]
  resource_group_name         = azurerm_resource_group.vnetconnection_rg.name
  network_security_group_name = azurerm_network_security_group.aks_nsg.name
}

resource "azurerm_network_security_group" "mysql_nsg" {
  name                = "${var.prefix}-mysql-nsg"
  location            = azurerm_resource_group.vnetconnection_rg.location
  resource_group_name = azurerm_resource_group.vnetconnection_rg.name
}

resource "azurerm_subnet_network_security_group_association" "mysql_nsg_assoc" {
  subnet_id                 = azurerm_subnet.mysql_flexible_server_subnet.id
  network_security_group_id = azurerm_network_security_group.mysql_nsg.id
}

resource "azurerm_network_security_rule" "mysql_allow_aks_subnet" {
  name                        = "Allow-MySQL-From-AKS-Subnet"
  priority                    = 200
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "3306"
  source_address_prefix       = azurerm_subnet.vnet1_subnet.address_prefixes[0]
  destination_address_prefix  = azurerm_subnet.mysql_flexible_server_subnet.address_prefixes[0]
  resource_group_name         = azurerm_resource_group.vnetconnection_rg.name
  network_security_group_name = azurerm_network_security_group.mysql_nsg.name
}

resource "azurerm_network_security_group" "pe_nsg" {
  name                = "${var.prefix}-pe-nsg"
  location            = azurerm_resource_group.vnetconnection_rg.location
  resource_group_name = azurerm_resource_group.vnetconnection_rg.name
}

resource "azurerm_subnet_network_security_group_association" "pe_nsg_assoc" {
  subnet_id                 = azurerm_subnet.subnet_se.id
  network_security_group_id = azurerm_network_security_group.pe_nsg.id
}

resource "azurerm_network_security_rule" "pe_allow_https_from_aks_subnet" {
  name                        = "Allow-HTTPS-From-AKS-Subnet"
  priority                    = 200
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = azurerm_subnet.vnet1_subnet.address_prefixes[0]
  destination_address_prefix  = azurerm_subnet.subnet_se.address_prefixes[0]
  resource_group_name         = azurerm_resource_group.vnetconnection_rg.name
  network_security_group_name = azurerm_network_security_group.pe_nsg.name
}

resource "azurerm_network_security_rule" "aks_allow_http_https_inbound" {
  name                         = "Allow-HTTP-HTTPS-Inbound"
  priority                     = 210
  direction                    = "Inbound"
  access                       = "Allow"
  protocol                     = "Tcp"
  source_port_range            = "*"
  destination_port_ranges      = ["80", "443"]
  source_address_prefix        = "*"
  destination_address_prefix   = "*"
  resource_group_name          = azurerm_resource_group.vnetconnection_rg.name
  network_security_group_name  = azurerm_network_security_group.aks_nsg.name
}
