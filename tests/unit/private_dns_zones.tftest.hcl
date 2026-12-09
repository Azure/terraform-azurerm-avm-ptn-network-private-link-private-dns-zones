mock_provider "azapi" {
  mock_data "azapi_client_config" {
    defaults = {
      subscription_resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000"
    }
  }
}

run "includes_partitioned_service_bus_and_event_hubs_dns_zones" {
  command = plan

  variables {
    enable_telemetry = false
    location         = "eastus"
    parent_id        = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/example"
  }

  override_module {
    target = module.regions
    outputs = {
      regions_by_name_or_display_name = {
        eastus = {
          geo_code = "eus"
          name     = "eastus"
        }
      }
    }
  }

  override_module {
    target = module.avm_interfaces
    outputs = {
      role_assignments_azapi = {}
    }
  }

  assert {
    condition     = output.private_link_private_dns_zones_map.azure_service_hub.zone_name == "privatelink.servicebus.windows.net"
    error_message = "The legacy Service Bus private link DNS zone must still be supported."
  }

  assert {
    condition     = output.private_link_private_dns_zones_map.azure_event_hubs_partitioned.zone_name == "privatelink.eventhubs.azure.net"
    error_message = "The partitioned Event Hubs private link DNS zone must be present."
  }

  assert {
    condition     = output.private_link_private_dns_zones_map.azure_service_bus_partitioned.zone_name == "privatelink.servicebus.azure.net"
    error_message = "The partitioned Service Bus private link DNS zone must be present."
  }

  providers = {
    azapi = azapi
  }
}
