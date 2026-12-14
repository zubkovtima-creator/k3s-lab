output "master_public_ip" {
  value = hcloud_server.k3s_master.ipv4_address
}

output "worker_public_ip" {
  value = hcloud_server.k3s_worker.ipv4_address
}
