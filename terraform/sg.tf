resource "yandex_vpc_security_group" "fp_sg" {
  name        = "final-project-sg"
  network_id  = yandex_vpc_network.fp_net.id
  description = "Rules for the final project"

  ingress {
    port = 22
    protocol = "TCP"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    port = 80
    protocol = "TCP"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    port = 443
    protocol = "TCP"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    port = 3306
    protocol = "TCP"
    v4_cidr_blocks = var.default_cidr
  }
  
  egress {
    protocol = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}
