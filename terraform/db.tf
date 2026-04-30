resource "yandex_mdb_mysql_cluster" "db" {
  name        = "final-project-mysql"
  environment = var.mysql_config.environment
  network_id  = yandex_vpc_network.fp_net.id
  version     = var.mysql_version
  security_group_ids = [yandex_vpc_security_group.fp_sg.id]

  resources {
    resource_preset_id = var.mysql_config.resources.preset_id
    disk_type_id       = var.mysql_config.resources.disk_type
    disk_size          = var.mysql_config.resources.disk_size
  }

  host {
    zone = var.default_zone
    subnet_id = yandex_vpc_subnet.fp_subnet.id
  }

  access {
    web_sql   = var.mysql_config.access.web_sql
    data_lens = var.mysql_config.access.data_lens
  }
}

resource "yandex_mdb_mysql_database" "db_name" {
  cluster_id = yandex_mdb_mysql_cluster.db.id
  name       = var.mysql_db_name
}

resource "yandex_mdb_mysql_user" "db_user" {
  cluster_id = yandex_mdb_mysql_cluster.db.id
  name       = var.mysql_user
  password   = data.yandex_lockbox_secret_version.db_password_from_lockbox.entries[0].text_value
  permission {
    database_name = yandex_mdb_mysql_database.db_name.name
    roles = ["ALL"]
  }
  depends_on = [data.yandex_lockbox_secret_version.db_password_from_lockbox]
}
