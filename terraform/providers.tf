terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
      # version = "~> 0.198.0" У этой версии баг, который не позволяет создать resource "yandex_container_registry_iam_binding" "public_pull"
      version = "~> 0.138.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }

  backend "s3" {
    
    shared_credentials_files = ["~/.aws/credentials"]
    profile                  = "default"
    region                   = "ru-central1"

    bucket  = "potapchuksa-netology-tfstate" # FIO-netology-tfstate
    key     = "dev1/dev1-terraform.tfstate"
    encrypt = false

    # НОВОЕ: Встроенный механизм блокировок (Terraform >= 1.6)
    # Не требует отдельной базы данных (DynamoDB/YDB)!
    use_lockfile = true

    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
    
    endpoints = {
      s3 = "https://storage.yandexcloud.net"
    }
  }

  required_version = ">=1.12.0"
}

provider "yandex" {
  service_account_key_file = file(var.auth_key_file)
  cloud_id                 = var.cloud_id
  folder_id                = var.folder_id
  zone                     = var.default_zone
}
