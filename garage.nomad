job "garage" {
  datacenters = ["homelab"]
  type        = "service"

  group "garage" {
    count = 1

    network {
      mode = "host"
      port "s3-api" {
        static = 3901
      }
      port "rpc" {
        static = 3900
      }
      port "admin" {
        static = 3902
      }
    }

    task "garage" {
      driver = "docker"

      config {
        image = "dxflrs/garage:v1.0.0"
        network_mode = "host"
        
        volumes = [
          "/mnt/storage/garage/meta:/meta",
          "/mnt/storage/garage/data:/data",
          "/mnt/storage/garage/config/garage.toml:/etc/garage.toml" 
        ]
      }

      resources {
        cpu    = 200
        memory = 512
      }

      env {
        GARAGE_METADATA_DIR = "/meta"
        GARAGE_DATA_DIR     = "/data"
        GARAGE_DB_ENGINE    = "sqlite"
        
        GARAGE_RPC_BIND_ADDR       = "[::]:3900"
        GARAGE_RPC_PUBLIC_ADDR     = "127.0.0.1:3900"
        GARAGE_S3_API_BIND_ADDR    = "[::]:3901"
        GARAGE_S3_REGION           = "home"
        GARAGE_ADMIN_API_BIND_ADDR = "[::]:3902"
        
        GARAGE_ALLOW_WORLD_READABLE_SECRETS = "true"
      }

      service {
        name = "garage-s3"
        port = "s3-api"
        tags = [
          "traefik.enable=true",
          "traefik.http.routers.garage-s3.rule=Host(`garage.lab.sellingtron.com`)",
          "traefik.http.routers.garage-s3.entrypoints=websecure",
          "traefik.http.routers.garage-s3.tls.certresolver=letsencrypt",
        ]
        check {
          type     = "tcp"
          interval = "60s"
          timeout  = "15s"
        }
      }

      service {
        name = "garage-admin"
        port = "admin"
        tags = [
          "traefik.enable=true",
          "traefik.http.routers.garage-admin.rule=Host(`garage-admin.lab.sellingtron.com`)",
          "traefik.http.routers.garage-admin.entrypoints=websecure",
          "traefik.http.routers.garage-admin.tls.certresolver=letsencrypt",
        ]
      }
    }
  }
}
