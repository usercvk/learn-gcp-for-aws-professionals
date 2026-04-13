run "verify_vpc_config" {
  command = plan

  assert {
    condition     = google_compute_network.vpc.routing_mode == "GLOBAL"
    error_message = "VPC routing mode should be GLOBAL"
  }

  assert {
    condition     = google_compute_network.vpc.auto_create_subnetworks == false
    error_message = "VPC auto_create_subnetworks should be false"
  }
}

run "verify_subnet_config" {
  command = plan

  assert {
    condition     = google_compute_subnetwork.subnet1.private_ip_google_access == true
    error_message = "Subnet 1 should have private_ip_google_access enabled"
  }
}

run "verify_vm_metadata" {
  command = plan

  assert {
    condition     = google_compute_instance.vm1.metadata["block-project-ssh-keys"] == "true"
    error_message = "VM instance must block project-wide SSH keys"
  }
}

run "verify_firewall_ingress" {
  command = plan

  assert {
    condition     = google_compute_firewall.ingress.direction == "INGRESS"
    error_message = "Firewall rule ingress direction should be INGRESS"
  }

  assert {
    condition     = google_compute_firewall.ingress.priority == 65530
    error_message = "Firewall rule ingress priority should be 65530"
  }
}
