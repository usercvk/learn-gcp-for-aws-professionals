#### GCP VPC - Global
# Unlike AWS where VPCs are Regional, GCP VPCs are Global by default.
# Subnets within the VPC will be assigned to specific Regions.
resource "google_compute_network" "vpc" {
  provider                = google.google_global
  name                    = "gcp-vpc-1"
  auto_create_subnetworks = false # Disables default subnets, similar to avoiding the default AWS VPC.
  routing_mode            = "GLOBAL"
  mtu                     = 1460

  lifecycle {
    prevent_destroy = false
  }
}

# GCP Subnet for Region 1
# Subnets are Regional in GCP (unlike AWS where they are tied to a specific Availability Zone).
resource "google_compute_subnetwork" "subnet1" {
  provider                 = google.google_global
  name                     = "subnet-1"
  ip_cidr_range            = "10.0.0.0/24"
  region                   = "northamerica-northeast1"
  network                  = google_compute_network.vpc.id

  # Enables private resources (no public IP) to reach Google APIs using Google's internal network.
  # This acts like AWS VPC Endpoints (Gateway/Interface Endpoints for AWS services).
  private_ip_google_access = true

  log_config {
    aggregation_interval = "INTERVAL_10_MIN"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }

}

# GCP Subnet for Region 2
resource "google_compute_subnetwork" "subnet2" {
  provider                 = google.google_global
  name                     = "subnet-2" ## _ is not allowed in name syntax -- "^(?:[a-z](?:[-a-z0-9]{0,61}[a-z0-9])?)$"
  ip_cidr_range            = "10.0.1.0/24"
  region                   = "northamerica-northeast2"
  network                  = google_compute_network.vpc.id
  private_ip_google_access = false

  log_config {
    aggregation_interval = "INTERVAL_10_MIN"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }

}

# GCP Public NAT (AWS NAT Gateway Equivalent)
# A Cloud Router is required to configure Cloud NAT.
# Together, they provide outbound internet access for resources without public IPs.
resource "google_compute_router" "nat" {
  provider = google.google_global
  name     = "nat"
  network  = google_compute_network.vpc.id
  region   = google_compute_subnetwork.subnet2.region
}

resource "google_compute_router_nat" "nat" {
  provider                           = google.google_global
  name                               = "nat"
  router                             = google_compute_router.nat.name
  region                             = google_compute_router.nat.region

  # Applies NAT to all subnets in the region, similar to routing all private subnets
  # through an AWS NAT Gateway in a public subnet.
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
  nat_ip_allocate_option             = "AUTO_ONLY"
  auto_network_tier                  = "STANDARD"

  log_config {
    enable = true
    filter = "ALL"
  }
}

# GCP Private VM(EC2 equivalent in AWS) - NO External IP - VM will use public NAT for egress access
resource "google_compute_instance" "vm1" {
  provider     = google.google_global
  name         = "vm"
  machine_type = "e2-micro"
  zone         = "northamerica-northeast2-a"

  boot_disk {
    initialize_params {
      image = "projects/debian-cloud/global/images/debian-12-bookworm-v20250709"
      size  = 10
      type  = "pd-balanced"
    }
    mode        = "READ_WRITE"
    auto_delete = true
  }

  network_interface {
    network    = google_compute_network.vpc.id
    subnetwork = google_compute_subnetwork.subnet2.name

    # Omitting 'access_config' block ensures the VM has no external (public) IP.
    # It acts like an EC2 instance in a private subnet.
    # access_config {
    #
    # }
  }

  # Network tags are used to target Firewall rules to specific instances.
  # This is the GCP equivalent of assigning AWS Security Groups.
  tags = ["test-vm"]
  # Lifecycle block is commented out to ensure the metadata security fix
  # (block-project-ssh-keys = true) is tracked and enforced by Terraform.
  # lifecycle {
  #   ignore_changes = [metadata]
  # }

  metadata = {
    block-project-ssh-keys = true
  }
}

# GCP FW - Ingress (AWS Security Group Inbound Rules Equivalent)
# Unlike AWS SGs which are attached to instances, GCP Firewall rules are network-wide
# and applied using 'target_tags'.
resource "google_compute_firewall" "ingress" {
  provider  = google.google_global
  name      = "allow-ingress"
  network   = google_compute_network.vpc.name
  direction = "INGRESS"
  priority  = "65530" # Note: In GCP, a lower number = higher priority.

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  # This allows SSH exclusively via Google's Identity-Aware Proxy (IAP) IP range.
  # This is a highly secure alternative to an AWS Bastion Host or Session Manager,
  # allowing SSH access without needing public IPs or managing key pairs directly.
  source_ranges = ["35.235.240.0/20"] ## Google IAP range
  target_tags   = ["test-vm"]

  log_config {
    metadata = "INCLUDE_ALL_METADATA"
  }

}

# GCP FW - Egress (AWS Security Group Outbound Rules Equivalent)
resource "google_compute_firewall" "deny_all_egress" {
  provider  = google.google_global
  name      = "deny-all-egress"
  network   = google_compute_network.vpc.name
  direction = "EGRESS"
  priority  = "10000" # Deny rule has lower priority than the allow rule below

  deny {
    protocol = "all"
    ports    = []
  }

  destination_ranges = ["0.0.0.0/0"]
  target_tags        = ["test-vm"]

  log_config {
    metadata = "INCLUDE_ALL_METADATA"
  }

}
resource "google_compute_firewall" "egress" {
  provider  = google.google_global
  name      = "allow-egress"
  network   = google_compute_network.vpc.name
  direction = "EGRESS"
  priority = "100"

  allow {
    protocol = "icmp"
  }

  destination_ranges = ["8.8.8.8/32"]
  target_tags        = ["test-vm"]

  log_config {
    metadata = "INCLUDE_ALL_METADATA"
  }

}