terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.0.0"
    }
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config" # Orunner do Tekton precisará de acesso a este arquivo ou ServiceAccount configurada
}

resource "kubernetes_deployment" "frontend" {
  metadata {
    name = "frontend-app"
    labels = {
      app = "frontend"
    }
  }

  spec {
    replicas = 2

    selector {
      match_labels = {
        app = "frontend"
      }
    }

    template {
      metadata {
        labels {
          app = "frontend"
        }
      }

      spec {
        container {
          image = "seu-registry/frontend-app:latest" # Deve ser atualizado dinamicamente pelo pipeline
          name  = "frontend"
          
          port {
            container_port = 80 # Nginx roda na porta 80 por padrão
          }

          resources {
            limits = {
              cpu    = "500m"
              memory = "512Mi"
            }
            requests = {
              cpu    = "250m"
              memory = "50Mi"
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "frontend" {
  metadata {
    name = "frontend-service"
  }
  spec {
    selector = {
      app = "frontend"
    }
    port {
      port        = 80
      target_port = 80
    }
    # "LoadBalancer" expõe o IP externamente em clouds (AWS/GCP/Azure).
    # Se estiver usando Ingress Controller, use "ClusterIP".
    type = "LoadBalancer" 
  }
}
