###cloud vars
variable "auth_key_file" {
  type        = string
  description = "Path to or the contents of the Service Account file in JSON format"
  default = "~/.authorized_key.json"
}

variable "cloud_id" {
  type        = string
  description = "https://cloud.yandex.ru/docs/resource-manager/operations/cloud/get-id"
}

variable "folder_id" {
  type        = string
  description = "https://cloud.yandex.ru/docs/resource-manager/operations/folder/get-id"
}

variable "default_zone" {
  type        = string
  default     = "ru-central1-a"
  description = "https://cloud.yandex.ru/docs/overview/concepts/geo-scope"
}

variable "default_cidr" {
  type        = list(string)
  default     = ["10.0.1.0/24"]
  description = "https://cloud.yandex.ru/docs/vpc/operations/subnet-create"
}

variable "vpc_name" {
  type        = string
  default     = "final_project"
  description = "VPC network&subnet name"
}

variable "vm_image_family" {
  description = "Image family for the boot disk"
  type        = string
  default     = "ubuntu-2004-lts"
}

variable "vm_platform_id" {
  description = "Platform ID"
  type        = string
  default     = "standard-v3"
}

variable "number_of_vm" {
  type        = number
  default     = 1
  description = "Number of web VMs"
}

variable "vm_config" {
  description = "Resource configuration for VMs"
  type = object({
    name        = string
    resources   = object({
      cores         = number
      memory        = number
      core_fraction = number
    })
    disk        = object({
      type          = string
      size          = number
    })
    preemptible = bool
    nat         = bool
  })

  default = {
    name        = "vm"
    resources   = {
      cores         = 2
      memory        = 2
      core_fraction = 20
    }
    disk        = {
      type          = "network-hdd"
      size          = 10
    }
    preemptible = true
    nat         = true
  }
}

variable "mysql_config" {
  type = object({
    environment = string
    resources = object({
      preset_id  = string
      disk_type  = string
      disk_size  = number
    })
    access = object({
      web_sql   = bool
      data_lens = bool
    })
  })

  default = {
    environment = "PRESTABLE"
    resources = {
      preset_id  = "s2.micro"
      disk_type  = "network-ssd"
      disk_size  = 10
    }
    access = {
      web_sql   = false
      data_lens = false
    }
  }  
}

variable "vms_ssh_root_key" {
  type        = string
  default     = "<your_ssh_ed25519_key>"
  description = "ssh-keygen -t ed25519"
}

variable "mysql_version" {
  type = string
  default = "8.0"
}

variable "mysql_user" {
  type = string
}

#variable "mysql_password" {
#  type = string
#  sensitive = true
#}

variable "mysql_db_name" {
  type = string
}

### Metadata

variable "metadata" {
  description = "Metadata for VMs"
  type        = map(string)
  default = {
    serial-port-enable = "1"
  }
}

