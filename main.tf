
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "2.4.0"
    }
  }
}


resource "local_file" "exemplo" {
  filename = "ola_mundo.txt"
  content  = "Terraform mudando texto teste teste, rodando com sucesso no Windows! Data: ${timestamp()}"
}