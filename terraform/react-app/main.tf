terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "2.4.0"
    }
  }
}

resource "local_file" "frontend_deploy" {
  content  = "Frontend deployed at ${timestamp()}"
  filename = "${path.module}/frontend_status.txt"
}
