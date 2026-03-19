# outputs.tf

output "vm_ips" {
  value = [
    for vm in proxmox_virtual_environment_vm.prototype_server :
    flatten([
      for iface in vm.ipv4_addresses :
      [for ip in iface : ip if ip != "127.0.0.1"]
    ])[0]
  ]
}

output "ansible_inventory_yaml" {
  value = yamlencode(
    zipmap(
      # keys → hostnames like ho-1, ho-2, ho-3
      [for idx in range(var.vm_count) : "${var.vm_name_prefix}-${idx + 1}"],

      # values → map with ansible_host = VM IP
      [for vm in proxmox_virtual_environment_vm.prototype_server :
        {
          ansible_host = flatten([
            for iface in vm.ipv4_addresses :
            [for ip in iface : ip if ip != "127.0.0.1"]
          ])[0]
        }
      ]
    )
  )
}

resource "local_file" "ansible_inventory" {
  filename = "${path.module}/inventory.yml"

  content = yamlencode({
    terciary_group = {
      hosts = zipmap(
        [for idx in range(var.vm_count) : "${var.vm_name_prefix}-${idx + 1}"],
        [for vm in proxmox_virtual_environment_vm.prototype_server :
          {
            ansible_host = flatten([
              for iface in vm.ipv4_addresses :
              [for ip in iface : ip if ip != "127.0.0.1"]
            ])[0]
          }
        ]
      )
    }
  })
}

output "debug_path" {
  value = abspath("${path.module}/../../secrets.sops.yaml")
}