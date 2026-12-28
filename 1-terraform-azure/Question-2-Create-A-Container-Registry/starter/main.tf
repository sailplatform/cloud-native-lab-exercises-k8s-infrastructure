terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0"
    }
  }
}

# Uses the subscription you logged in to with "az login"
provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "lab" {
  name     = "lab-k8sinfra-tf02-rg"
  location = var.location
  tags = {
    course = "cloud-native"
  }
}

# TODO: add the container registry here.
