output "subscriptions" {
  description = "Map (same keys as var.subscriptions) of every output from each subscription created -- see upstream module docs for the full shape."
  value       = module.subscription
}

output "subscription_ids" {
  description = "Map (same keys as var.subscriptions) of subscription IDs (bare GUIDs)."
  value       = { for k, v in module.subscription : k => v.subscription_id }
}

output "names" {
  description = "Map (same keys as var.subscriptions) of each subscription's alias name and display name: the generated org-standard name, or with name_override = true the entry's own."
  value = {
    subscriptions = {
      for k in keys(var.subscriptions) : k => {
        alias_name   = local.subscriptions_alias_names[k]
        display_name = local.subscriptions_display_names[k]
      }
    }
  }

  precondition {
    condition     = length(distinct(compact(values(local.subscriptions_alias_names)))) == length(compact(values(local.subscriptions_alias_names)))
    error_message = "Several entries of var.subscriptions resolve to the same alias name. Give them distinct `instance` (or `workload`) values, or set name_override = true and name them yourself."
  }

  precondition {
    condition     = length(local.name_override_errors) == 0
    error_message = var.name_override ? "name_override = true takes every name as given, but these new subscriptions have no alias name: ${join(", ", local.name_override_errors)}." : "name_override = false generates every name with terraform-azure-naming, but these entries set one: ${join(", ", local.name_override_errors)}. Remove it, or set name_override = true to use your own names."
  }
}

output "subscription_resource_ids" {
  description = "Map (same keys as var.subscriptions) of subscription resource IDs (`/subscriptions/<guid>`)."
  value       = { for k, v in module.subscription : k => v.subscription_resource_id }
}
