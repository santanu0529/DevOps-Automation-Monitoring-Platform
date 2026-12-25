variable "image_tag" {
  type    = string
  default = "latest"
}

job "nginx-app" {
  datacenters = ["dc1"]
  type        = "service"

  update {
    max_parallel     = 1
    min_healthy_time = "10s"
    healthy_deadline = "2m"
    auto_revert      = true
  }

  reschedule {
    attempts       = 5
    interval       = "1h"
    delay          = "30s"
    delay_function = "exponential"
    max_delay      = "5m"
    unlimited      = false
  }

  group "nginx" {
    count = 1

    restart {
      attempts = 3
      interval = "30m"
      delay    = "10s"
      mode     = "fail"
    }

    network {
      port "http" {
        to = 8080
      }
    }

    task "nginx" {
      driver         = "docker"
      shutdown_delay = "5s"

      config {
        image = "ghcr.io/santanu0529/devops-intern-final/nginx-app:${var.image_tag}"
        ports = ["http"]
      }

      resources {
        cpu    = 100
        memory = 64
      }

      service {
        provider = "consul"
        name     = "nginx-app"
        port     = "http"
        tags     = ["nginx", "devops-assessment"]

        check {
          name     = "nginx-health"
          type     = "http"
          path     = "/healthz"
          interval = "10s"
          timeout  = "2s"
        }
      }
    }
  }
}
