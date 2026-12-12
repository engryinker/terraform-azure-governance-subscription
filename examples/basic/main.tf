terraform {
  required_version = ">= 1.10.0"
}

module "governance-subscription" {
  source = "../.."

  location = "eastus"

  workload    = "example"
  env         = "dev"
  owner       = "cloud-ops@copeland.com"
  cost_center = "CC-7200"

  subscriptions = {} # see README Inputs table / upstream module docs for the per-entry schema
}
