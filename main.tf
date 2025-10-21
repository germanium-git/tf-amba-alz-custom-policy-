data "azapi_client_config" "current" {}

provider "alz" {
  library_overwrite_enabled = true
  library_references = [
    {
      path = "platform/amba"
      ref  = "2025.07.0"
    },
    {
      custom_url = "${path.root}/lib"
    }
  ]
}

provider "azurerm" {
  alias           = "management"
  subscription_id = var.management_subscription_id != "" ? var.management_subscription_id : data.azapi_client_config.current.subscription_id
  features {}
}

# Local values to extract management group names from the custom architecture definition JSON file - required for policy assignment modifications
locals {
  root_management_group_name = jsondecode(file("${path.root}/lib/custom.alz_architecture_definition.json")).management_groups[0].id
  platform_management_group_name = jsondecode(file("${path.root}/lib/custom.alz_architecture_definition.json")).management_groups[1].id
  sandbox_management_group_name = jsondecode(file("${path.root}/lib/custom.alz_architecture_definition.json")).management_groups[2].id
}


# Terraform Azure Verified Pattern Module for Azure Landing Zone
# https://registry.terraform.io/modules/Azure/avm-ptn-alz/azurerm/latest
# https://github.com/Azure/terraform-azurerm-avm-ptn-alz
module "amba_policy" {
  source  = "Azure/avm-ptn-alz/azurerm"
  version = "0.12.0"

  enable_telemetry = false

  architecture_name  = "custom"
  location           = var.location
  parent_resource_id = data.azapi_client_config.current.tenant_id

  # Optional Inputs:

  policy_assignments_to_modify = {
    (local.platform_management_group_name) = {
      policy_assignments = {
        Deploy-AMBA-Storage = {
          parameters = {
            ALZMonitorResourceGroupLocation = jsonencode({ value = "westeurope" })
          }
        }
      }
    }
  }
  policy_default_values = {
    amba_alz_management_subscription_id = jsonencode({ value = var.management_subscription_id != "" ? var.management_subscription_id : data.azapi_client_config.current.subscription_id })
    amba_alz_resource_group_location    = jsonencode({ value = var.location })
    amba_alz_resource_group_name        = jsonencode({ value = var.resource_group_name })
    amba_alz_resource_group_tags        = jsonencode({ value = var.tags })
    amba_alz_disable_tag_name           = jsonencode({ value = var.amba_disable_tag_name })
    amba_alz_disable_tag_values         = jsonencode({ value = var.amba_disable_tag_values })
    amba_alz_action_group_email         = jsonencode({ value = var.action_group_email })
    amba_alz_arm_role_id                = jsonencode({ value = var.action_group_arm_role_id })
    amba_alz_webhook_service_uri        = jsonencode({ value = var.webhook_service_uri })
    amba_alz_event_hub_resource_id      = jsonencode({ value = var.event_hub_resource_id })
    amba_alz_function_resource_id       = jsonencode({ value = var.function_resource_id })
    amba_alz_function_trigger_url       = jsonencode({ value = var.function_trigger_uri })
    amba_alz_logicapp_resource_id       = jsonencode({ value = var.logic_app_resource_id })
    amba_alz_logicapp_callback_url      = jsonencode({ value = var.logic_app_callback_url })
    amba_alz_byo_action_group           = jsonencode({ value = var.bring_your_own_action_group_resource_id })
  }
}


# Other Optional Inputs:
# delays
# dependencies
# enable_telemetry
# management_group_hierarchy_settings
# management_group_role_assignments
# override_policy_definition_parameter_assign_permissions_set
# override_policy_definition_parameter_assign_permissions_unset
# partner_id
# policy_assignment_non_compliance_message_settings
# resource_api_versions
# retries
# role_assignment_definition_lookup_enabled
# role_assignment_name_use_random_uuid
# schema_validation_enabled
# subscription_placement
# timeouts
