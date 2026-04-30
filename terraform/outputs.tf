output "vm_public_ip" {
  value = yandex_compute_instance.vm[0].network_interface.0.nat_ip_address
  description = "Публичный IP ВМ для доступа к приложению"
}

output "mysql_host" {
  value     = yandex_mdb_mysql_cluster.db.host.0.fqdn
  sensitive = true
  description = "Хост управляемой БД"
}

output "registry_id" {
  value     = yandex_container_registry.registry.id
  sensitive = true
  description = "ID Container Registry для авторизации"
}

output "mysql_port" {
  value = 3306
}

output "mysql_db_name" {
  value = var.mysql_db_name
}

output "mysql_user" {
  value = var.mysql_user
}

output "mysql_password" {
  value = data.yandex_lockbox_secret_version.db_password_from_lockbox.entries[0].text_value
  sensitive = true
  depends_on = [data.yandex_lockbox_secret_version.db_password_from_lockbox]
}
