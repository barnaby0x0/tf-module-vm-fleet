# locals {
#   default_template_vars = {
#     http_server_url = var.http_server_url
#   }

#   merged_template_vars = merge(local.default_template_vars, var.template_vars)

#   vm_configs = flatten([
#     for file in fileset(var.vm_configs_dir, "*.yaml") : [
#       base64encode(templatefile("${var.vm_configs_dir}/${file}", local.merged_template_vars))
#     ]
#   ])
# }

locals {
  default_template_vars = {
    http_server_url = var.http_server_url
  }

  merged_template_vars = merge(local.default_template_vars, var.template_vars)

  # Si vm_config_files est vide, on scanne le dossier
  resolved_files = coalescelist(
    var.vm_config_files,
    var.vm_configs_dir != "" ? [for f in fileset(var.vm_configs_dir, "*.yaml") : "${var.vm_configs_dir}/${f}"] : []
  )

  vm_configs = [
    for file in local.resolved_files :
      base64encode(templatefile(file, local.merged_template_vars))
  ]
}

module "vms" {
  source         = "git::https://gitlab.com/devops-0x0/tf-module-vms.git?ref=1.0.0"
  proxmox_url    = var.proxmox_url
  api_token      = var.api_token
  vm_definitions = local.vm_configs
}
