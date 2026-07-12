# Backend Group для ALB
resource "yandex_alb_backend_group" "lamp" {
  name = "lamp-backend-group"

  http_backend {
    name             = "lamp-http-backend"
    weight           = 1
    port             = 80
    target_group_ids = [yandex_alb_target_group.lamp.id]
    healthcheck {
      timeout             = "3s"
      interval            = "5s"
      healthy_threshold   = 2
      unhealthy_threshold = 2
      http_healthcheck {
        path = "/"
      }
    }
  }
}

# Target Group для ALB
resource "yandex_alb_target_group" "lamp" {
  name = "lamp-alb-tg"

  dynamic "target" {
    for_each = yandex_compute_instance_group.lamp.instances
    content {
      subnet_id  = yandex_vpc_subnet.public.id
      ip_address = target.value.network_interface[0].ip_address
    }
  }
}

# HTTP Router
resource "yandex_alb_http_router" "lamp" {
  name = "lamp-router"
}

# Virtual Host
resource "yandex_alb_virtual_host" "lamp" {
  name           = "lamp-host"
  http_router_id = yandex_alb_http_router.lamp.id
  route {
    name = "default-route"
    http_route {
      http_route_action {
        backend_group_id = yandex_alb_backend_group.lamp.id
      }
    }
  }
}

# Application Load Balancer
resource "yandex_alb_load_balancer" "lamp" {
  name       = "lamp-alb"
  network_id = yandex_vpc_network.vpc_nat.id

  allocation_policy {
    location {
      zone_id   = var.default_zone
      subnet_id = yandex_vpc_subnet.public.id
    }
  }

  listener {
    name = "http-listener"
    endpoint {
      address {
        external_ipv4_address {
        }
      }
      ports = [80]
    }
    http {
      handler {
        http_router_id = yandex_alb_http_router.lamp.id
      }
    }
  }
}
