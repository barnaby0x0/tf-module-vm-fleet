locals {
  default_template_vars = {
    http_server_url = var.http_server_url
  }

  merged_template_vars = merge(local.default_template_vars, var.template_vars)

  # Si vm_config_files est vide, on scanne le dossier
  resolved_files = coalescelist(
    var.config_files,
    var.configs_dir != "" ? [for f in fileset(var.configs_dir, "*.yaml") : "${var.configs_dir}/${f}"] : []
  )

  configs = [
    for file in local.resolved_files :
      base64encode(templatefile(file, local.merged_template_vars))
  ]
}

module "vms" {
  source         = "git::https://gitlab.com/devops-0x0/tf-module-vms.git?ref=main"
  count          = var.fleet_type == "vm" ? 1 : 0
  # proxmox_url    = var.proxmox_url
  # api_token      = var.api_token
  vm_definitions = local.configs
}

module "containers" {
  source         = "git::https://gitlab.com/devops-0x0/tf-module-containers.git?ref=main"
  count          = var.fleet_type == "container" ? 1 : 0
  # proxmox_url    = var.proxmox_url
  # api_token      = var.api_token
  definitions = local.configs
}

output "name" {
  value = local.merged_template_vars
}

output "configs" {
  value = local.configs
}