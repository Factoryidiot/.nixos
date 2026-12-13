# Phase 1 skeleton. Reads the service registry and plans Incus instances.
# Nothing here is applied to Tahi yet. Existing guests must be imported
# (see README) before the first apply, otherwise OpenTofu will try to create them.

locals {
  registry = yamldecode(file("${path.module}/../services/tahi.yaml"))
  services = { for s in local.registry.services : s.name => s }
  defaults = local.registry.defaults
}


resource "incus_instance" "guest" {
  for_each = local.services

  name     = each.value.name
  remote   = local.registry.incus_remote
  project  = local.registry.incus_project
  type     = "container"
  image    = local.defaults.image
  profiles = [local.defaults.profile]
  running  = true

  config = lookup(each.value, "config", {})

  dynamic "device" {
    for_each = { for d in lookup(each.value, "devices", []) : d.name => d }
    content {
      name       = device.value.name
      type       = device.value.type
      properties = device.value.properties
    }
  }

  lifecycle {
    # Guests were created outside OpenTofu (Nix + cloud-init). Never recreate them.
    prevent_destroy = true

    # Not recorded by Incus on import, or owned by cloud-init/Nix for now.
    # Remove entries as each concern moves into the registry / Ansible.
    ignore_changes = [
      image,
      remote,
      project,
      config["user.user-data"],
    ]
  }
}
