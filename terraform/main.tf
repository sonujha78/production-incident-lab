terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.6"
    }
  }
}

provider "docker" {}

resource "docker_network" "lab" {
  name = "pil_net"
}

resource "docker_volume" "data" {
  for_each = toset(["pil_pgdata", "pil_mqdata"])
  name     = each.key
}
