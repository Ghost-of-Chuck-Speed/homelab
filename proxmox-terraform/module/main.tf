# main.tf

resource "proxmox_virtual_environment_vm" "prototype_server" {
  count       = var.vm_count
  name        = "${var.vm_name_prefix}-${count.index + 1}"
  node_name   = "vm"
  on_boot     = true

  cpu {
    cores   = var.cores
    sockets = 1
    type    = "host"
  }

  memory {
    dedicated = var.memory
  }

  agent {
    enabled = true
  }

  clone {
    vm_id = 1000
    full  = true
  }

  lifecycle {
    ignore_changes = [
      # Ignore everything related to disks or hotplug (Proxmox provider doesn't expose ide2)
      # You can ignore the clone block if you don't want Terraform to try updating it
      clone,
      network_device,
      agent,
    ]
  }
 
  network_device {
    bridge = var.nic
    model  = "virtio"
  }
  
  initialization {
    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }
  }
}
