terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.0.0"
    }
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config" # Adjust as needed for the Tekton runner
}

resource "kubernetes_deployment" "backend" {
  metadata {
    name = "backend-app"
    labels = {
      app = "backend"
    }
  }

  spec {
    replicas = 2

    selector {
      match_labels = {
        app = "backend"
      }
    }

    template {
      metadata {
        labels {
          app = "backend"
        }
      }

      spec {
        container {
          image = "seu-registry/backend-app:latest" # precisa ser dinâmico no pipeline
          name  = "backend"
          
          port {
            container_port = 3001
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "backend" {
  metadata {
    name = "backend-service"
  }
  spec {
    selector = {
      app = "backend"
    }
    port {
      port        = 80
      target_port = 3001
    }
    type = "ClusterIP"
  }
}
