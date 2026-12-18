terraform {
  required_version = ">= 1.6.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.2"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "docker" {
  host = var.docker_host
}

resource "random_password" "db" {
  length  = 24
  special = false
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_network" "net" {
  name = "catshop-net"
}

resource "docker_volume" "pgdata" {
  name = "catshop-pgdata"
}

resource "docker_container" "db" {
  name    = "db"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_PASSWORD=${random_password.db.result}",
  ]

  volumes {
    volume_name    = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }

  networks_advanced {
    name    = docker_network.net.name
    aliases = ["db"]
  }
}

resource "docker_container" "web" {
  count    = var.web_count
  name     = "web-${count.index}"
  hostname = "web-${count.index}"
  image    = docker_image.nginx.image_id
  restart  = "unless-stopped"

  upload {
    file    = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/web.conf.tftpl", {})
  }

  networks_advanced {
    name = docker_network.net.name
  }

  depends_on = [docker_container.db]
}

resource "docker_container" "proxy" {
  name    = "proxy"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  ports {
    internal = 80
    external = var.port
    ip       = var.bind_ip
  }

  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      backends = [for c in docker_container.web : c.name]
    })
  }

  networks_advanced {
    name = docker_network.net.name
  }
}