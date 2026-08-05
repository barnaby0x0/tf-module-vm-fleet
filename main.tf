locals {
  default_template_vars = {
    # http_server_url = var.http_server_url
  }

  merged_template_vars = merge(local.default_template_vars, var.template_vars)

  templated_config_files = [
    for group in var.config_files :
    [for f in group : templatefile(f, local.merged_template_vars)]
  ]

  merged = {
    for idx, group in local.templated_config_files :
    "vm-${idx}" => jsondecode(provider::yamlutils::mergeyaml([for c in group : c]...))
  }

  configs = [
    for _, v in local.merged : v
  ]

}

module "vms" {
  source         = "git::https://gitlab.com/devops-0x0/tf-module-vms.git?ref=yamlutils"
  count          = var.fleet_type == "vm" ? 1 : 0
  vm_definitions = local.configs
}

module "containers" {
  source      = "git::https://gitlab.com/devops-0x0/tf-module-containers.git?ref=main"
  count       = var.fleet_type == "container" ? 1 : 0
  definitions = local.configs
}

