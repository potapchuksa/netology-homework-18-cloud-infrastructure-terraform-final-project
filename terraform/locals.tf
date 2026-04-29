locals {
  vm_metadata = merge(
    var.metadata,
    {
      ssh-keys = "ubuntu:${var.vms_ssh_root_key}"
      user-data = file("${path.module}/cloud-init.sh")
    }
  )
}
