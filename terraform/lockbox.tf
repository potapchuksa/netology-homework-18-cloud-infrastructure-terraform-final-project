resource "yandex_lockbox_secret" "db_password" {
  name        = "final-project-db-password"
  description = "Auto-generated password for MySQL app_user"
}

resource "random_password" "db_password" {
  length           = 16
  special          = true
  override_special = "!@#$%^&*()-_=+[]{}|:,.?"
  
  keepers = {
    cluster_id = yandex_mdb_mysql_cluster.db.id
  }
}

resource "yandex_lockbox_secret_version_hashed" "db_creds" {
  secret_id = yandex_lockbox_secret.db_password.id
  
  key_1        = "password"
  text_value_1 = random_password.db_password.result
}

data "yandex_lockbox_secret_version" "db_password_from_lockbox" {
  secret_id = yandex_lockbox_secret.db_password.id
  depends_on = [yandex_lockbox_secret_version_hashed.db_creds]
}
