variable "resource_group_name" {
  type        = string
  description = "Target Azure Resource Group name."
}

variable "location" {
  type        = string
  description = "Azure region for the virtual network."
}

variable "vnet_name" {
  type        = string
  description = "Name of the Azure Virtual Network."
}

variable "address_space" {
  type        = list(string)
  description = "CIDR address space for the virtual network."
}

variable "subnet_name" {
  type        = string
  description = "Name of the primary subnet."
}

variable "subnet_prefix" {
  type        = string
  description = "CIDR prefix for the primary subnet."
}