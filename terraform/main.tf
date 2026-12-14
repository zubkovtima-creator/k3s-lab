provider "hcloud" {
  token = var.hcloud_token
}

resource "hcloud_ssh_key" "devops_key" {
  name       = "k3s-lab-key"
  public_key = file(var.ssh_public_key_path)
}

resource "hcloud_network" "k3s_net" {
  name     = "k3s-vpc"
  ip_range = "10.10.0.0/16"
}

resource "hcloud_network_subnet" "k3s_subnet" {
  network_id   = hcloud_network.k3s_net.id
  type         = "cloud"
  network_zone = "eu-central"
  ip_range     = "10.10.1.0/24"
}

resource "hcloud_firewall" "k3s_fw" {
  name = "k3s-firewall"

  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "22"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "80"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "443"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "6443"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
   rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "30000-32767"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
}

resource "hcloud_server" "k3s_master" {
  name         = "k3s-master"
  server_type  = var.server_type
  image        = "ubuntu-24.04"
  location     = var.location
  ssh_keys     = [hcloud_ssh_key.devops_key.id]
  firewall_ids = [hcloud_firewall.k3s_fw.id]

  network {
    network_id = hcloud_network.k3s_net.id
    ip         = "10.10.1.10"
  }
  depends_on = [hcloud_network_subnet.k3s_subnet]
}

resource "hcloud_server" "k3s_worker" {
  name         = "k3s-worker"
  server_type  = var.server_type
  image        = "ubuntu-24.04"
  location     = var.location
  ssh_keys     = [hcloud_ssh_key.devops_key.id]
  firewall_ids = [hcloud_firewall.k3s_fw.id]

  network {
    network_id = hcloud_network.k3s_net.id
    ip         = "10.10.1.11"
  }
  depends_on = [hcloud_network_subnet.k3s_subnet]
}

resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../ansible/inventory/hosts.ini"
  content  = <<-EOT
    [masters]
    k3s-master ansible_host=${hcloud_server.k3s_master.ipv4_address} private_ip=10.10.1.10

    [workers]
    k3s-worker ansible_host=${hcloud_server.k3s_worker.ipv4_address} private_ip=10.10.1.11

    [all:vars]
    ansible_user=root
    ansible_ssh_common_args='-o StrictHostKeyChecking=no'
  EOT
}
