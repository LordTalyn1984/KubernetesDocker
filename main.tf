# 1. NAMESPACE ISOLATION
resource "kubernetes_namespace" "dev_env" {
  metadata {
    name = var.namespace
  }
}

# 2. SECRET MANAGEMENT (Never hardcode passwords!)
resource "kubernetes_secret" "mysql_auth" {
  metadata {
    name      = "mysql-auth"
    namespace = kubernetes_namespace.dev_env.metadata.0.name
  }

  data = {
    "mysql-root-password" = var.root_password
    "mysql-user"          = var.db_user
    "mysql-password"      = var.db_password
  }

  type = "Opaque"
}

# 3. HEADLESS SERVICE (The "Linux DNS" Logic)
# This creates a DNS record: mysql-0.mysql-svc.dev-ops.svc.cluster.local
resource "kubernetes_service" "mysql_svc" {
  metadata {
    name      = "mysql-svc"
    namespace = kubernetes_namespace.dev_env.metadata.0.name
  }

  spec {
    selector = {
      app = "mysql"
    }
    
    # "None" makes it headless -> direct DNS resolution to Pod IP
    cluster_ip = "None" 

    port {
      port        = 3306
      target_port = 3306
    }
  }
}

# 4. STATEFULSET (The DB Engine)
resource "kubernetes_stateful_set" "mysql" {
  metadata {
    name      = "mysql"
    namespace = kubernetes_namespace.dev_env.metadata.0.name
    labels = {
      app = "mysql"
    }
  }

  spec {
    service_name = kubernetes_service.mysql_svc.metadata.0.name
    replicas     = 1 

    selector {
      match_labels = {
        app = "mysql"
      }
    }

    template {
      metadata {
        labels = {
          app = "mysql"
        }
      }

      spec {
        container {
          name  = "mysql"
          image = "mysql:8.0" # Standard, stable image

          # Inject Secrets as Environment Variables
          env {
            name = "MYSQL_ROOT_PASSWORD"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.mysql_auth.metadata.0.name
                key  = "mysql-root-password"
              }
            }
          }

          port {
            container_port = 3306
          }

          # Mount the Volume
          volume_mount {
            name       = "mysql-persistent-storage"
            mount_path = "/var/lib/mysql"
          }
        }
      }
    }

    # 5. PERSISTENT VOLUME CLAIM (The "Hard Drive")
    volume_claim_template {
      metadata {
        name = "mysql-persistent-storage"
      }
      spec {
        access_modes = ["ReadWriteOnce"]
        resources {
          requests = {
            storage = "1Gi" # Small for lab, scalable for prod
          }
        }
      }
    }
  }
}