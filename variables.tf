variable "proxmox_url" {
  type = string
}

variable "api_token" {
  type = string
}

variable "target_node" {
  description = "Proxmox node"
  type        = string
  default     = "pve"
}

# variable "vm_configs_dir" {
#   description = "Vm Configuration directory"
#   type        = string
#   default     = "vm_configs"
# }

variable "config_files" {
  description = "Liste des chemins vers les fichiers YAML (si vide, utilise vm_configs_dir)"
  type        = list(string)
  default     = []
}

variable "configs_dir" {
  description = "Dossier contenant les fichiers YAML (utilisé si vm_config_files est vide)"
  type        = string
  default     = ""
}


variable "http_server_url" {
  description = "The http server ip"
  type        = string
  default     = "192.168.1.31:8080"
}

variable "template_vars" {
  description = "Variables to pass to the YAML templates"
  type        = map(string)
  default     = {}
}

variable "fleet_type" {
  description = "The type of the fleet [container|vm]"
  type = string
  default = "vm"
}