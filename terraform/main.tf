resource "yandex_vpc_network" "fp_net" {
  name = var.vpc_name
}

resource "yandex_vpc_subnet" "fp_subnet" {
  name           = var.vpc_name
  zone           = var.default_zone
  network_id     = yandex_vpc_network.fp_net.id
  v4_cidr_blocks = var.default_cidr
}

data "yandex_compute_image" "ubuntu" {
  family = var.vm_image_family
}

resource "yandex_iam_service_account" "vm_sa" {
  name = "final-project-vm-sa"
}

resource "yandex_resourcemanager_folder_iam_member" "vm_sa_role" {
  folder_id = var.folder_id
  role      = "container-registry.images.puller"
  member    = "serviceAccount:${yandex_iam_service_account.vm_sa.id}"
}

resource "yandex_container_registry" "registry" {
  folder_id = var.folder_id
  name      = "final-project-registry"
}

#resource "yandex_container_registry_iam_binding" "public_pull" {
#  registry_id = yandex_container_registry.registry.id
#  role        = "container-registry.images.puller"
#  members     = ["system:allUsers"]
#}

resource "yandex_resourcemanager_folder_iam_member" "public_pull" {
  folder_id = var.folder_id
  role      = "container-registry.images.puller"
  member    = "system:allUsers"
}
