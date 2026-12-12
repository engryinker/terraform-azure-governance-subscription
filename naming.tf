# Org naming & tagging standard (Azure Naming & Tagging Standard runbook v1.0).
# Names: sub-<org>-<dept>-<env>-<instance> (runbook 2.5) from
#        terraform-azure-naming, used as both the alias name and the display
#        name; or with name_override = true each entry's own names, as is.
# Tags:  terraform-azure-tags, merged over the entry's own tags.

module "tags" {
  source = "git::https://github.com/engryinker/terraform-azure-tags.git?ref=v2.0.0"

  env              = var.env
  owner            = var.owner
  cost_center      = var.cost_center
  workload         = var.workload
  managed_by       = var.managed_by
  recommended_tags = var.recommended_tags
  additional_tags  = var.additional_tags
}

module "naming_subscriptions" {
  source   = "git::https://github.com/engryinker/terraform-azure-naming.git?ref=v2.0.0"
  for_each = var.name_override ? {} : var.subscriptions

  org            = var.org
  workload       = coalesce(each.value.workload, var.workload)
  env            = var.env
  instance       = coalesce(each.value.instance, var.instance)
  resource_types = ["subscription"]
}

locals {
  subscriptions_alias_names = {
    for k, v in var.subscriptions : k => var.name_override ? v.subscription_alias_name : module.naming_subscriptions[k].names.subscription
  }
  subscriptions_display_names = {
    for k, v in var.subscriptions : k => var.name_override ? (v.subscription_display_name != null ? v.subscription_display_name : v.subscription_alias_name) : module.naming_subscriptions[k].names.subscription
  }
  subscriptions_tags = {
    for k, v in var.subscriptions : k => merge(v.tags == null ? {} : v.tags, module.tags.tags, { for w in compact([v.workload]) : "workload" => w })
  }

  # Entries that break the name_override contract: a name set while names are
  # generated, or no alias name for a new subscription while names are taken
  # as given.
  name_override_errors = concat(
    [for k, v in var.subscriptions : "subscriptions[\"${k}\"].subscription_alias_name / subscription_display_name" if !var.name_override && (v.subscription_alias_name != null || v.subscription_display_name != null)],
    [for k, v in var.subscriptions : "subscriptions[\"${k}\"].subscription_alias_name" if var.name_override && v.subscription_alias_enabled && v.subscription_alias_name == null],
  )
}
