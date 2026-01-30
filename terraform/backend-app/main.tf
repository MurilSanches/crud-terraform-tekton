terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "2.4.0"
    }
  }
}

resource "local_file" "backend_deploy" {
  content  = "Backend deployed at ${timestamp()}"
  filename = "${path.module}/backend_status.txt"
}
