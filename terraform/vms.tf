resource "yandex_compute_instance" "vm" {
  count       = var.number_of_vm 

  name        = "${var.vm_config.name}-${count.index + 1}"
  hostname    = "${var.vm_config.name}-${count.index + 1}"

  platform_id = var.vm_platform_id

  resources {
    cores         = var.vm_config.resources.cores
    memory        = var.vm_config.resources.memory
    core_fraction = var.vm_config.resources.core_fraction
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
      type     = var.vm_config.disk.type
      size     = var.vm_config.disk.size
    }
  }

  scheduling_policy {
    preemptible = var.vm_config.preemptible
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.fp_subnet.id
    nat       = var.vm_config.nat
    security_group_ids = [yandex_vpc_security_group.fp_sg.id]
  }

  depends_on = [yandex_mdb_mysql_cluster.db]

  metadata = local.vm_metadata
}
