terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "environment" {
  type    = string
  default = "staging"
}

variable "replicas" {
  type    = number
  default = 5
}

resource "local_file" "app_config" {
  filename = "${path.module}/config-${var.environment}.txt"
  content  = "app=my-site\nenvironment=${var.environment}\nreplicas=${var.replicas}\n"
}

output "config_file" {
  value = local_file.app_config.filename
}
