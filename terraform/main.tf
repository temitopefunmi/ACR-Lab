terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
}

data "azurerm_resource_group" "lab" {
  name = "Temitope-uksouth"
}

resource "azurerm_container_registry" "acr" {
  name                = "temitopefunmiacr888"
  resource_group_name = data.azurerm_resource_group.lab.name
  location            = data.azurerm_resource_group.lab.location
  sku                 = "Basic"
  admin_enabled       = true
}

resource "azurerm_virtual_network" "lab" {
  name                = "vnet-container-lab"
  location            = data.azurerm_resource_group.lab.location
  resource_group_name = data.azurerm_resource_group.lab.name
  address_space       = ["10.0.0.0/16"]
}

resource "azurerm_subnet" "containerapps" {
  name                 = "snet-containerapps"
  resource_group_name  = data.azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = ["10.0.0.0/23"]

  delegation {
    name = "containerapps-delegation"

    service_delegation {
      name = "Microsoft.App/environments"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action"
      ]
    }
  }
}

resource "azurerm_log_analytics_workspace" "lab" {
  name                = "log-container-lab"
  location            = data.azurerm_resource_group.lab.location
  resource_group_name = data.azurerm_resource_group.lab.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

resource "azurerm_container_app_environment" "lab" {
  name                       = "cae-container-lab"
  location                   = data.azurerm_resource_group.lab.location
  resource_group_name        = data.azurerm_resource_group.lab.name
  log_analytics_workspace_id = azurerm_log_analytics_workspace.lab.id
  infrastructure_subnet_id   = azurerm_subnet.containerapps.id
  lifecycle {
  ignore_changes = [
    infrastructure_resource_group_name,
    tags,
    ]
  }
}

resource "azurerm_container_app" "lab" {
  name                         = "ca-lab1-app"
  container_app_environment_id = azurerm_container_app_environment.lab.id
  resource_group_name          = data.azurerm_resource_group.lab.name
  revision_mode                = "Single"

  registry {
    server               = azurerm_container_registry.acr.login_server
    username             = azurerm_container_registry.acr.admin_username
    password_secret_name = "acr-password"
  }

  secret {
    name  = "acr-password"
    value = azurerm_container_registry.acr.admin_password
  }

  template {
    min_replicas = 1
    max_replicas = 2

    container {
      name   = "lab1-app"
      image  = "${azurerm_container_registry.acr.login_server}/lab1-starter-app:v1.0.0"
      cpu    = 0.5
      memory = "1Gi"

      env {
        name  = "INTERN_NAME"
        value = "Temitope Olayinka"
      }

      env {
        name  = "CLOUD_PLATFORM"
        value = "Azure"
      }

      env {
        name  = "ENVIRONMENT"
        value = "dev"
      }

      env {
        name  = "APP_VERSION"
        value = "v1.0.0"
      }

      env {
        name  = "APP_STATUS"
        value = "healthy"
      }
    }
  }

  ingress {
    external_enabled = true
    target_port      = 8000

    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }
}
