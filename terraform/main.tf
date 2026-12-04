terraform {
  required_version = ">= 1.5.0"
}

variable "cluster_name" {
  type    = string
  default = "homelab-cluster"
}

resource "null_resource" "k3d_cluster" {
  triggers = {
    cluster_name = var.cluster_name
    eviction_cfg = "200Mi"
  }

  provisioner "local-exec" {
    command = "k3d cluster create ${var.cluster_name} --servers 1 --agents 2 --port '8080:80@loadbalancer' --k3s-arg '--kubelet-arg=eviction-hard=nodefs.available<200Mi,imagefs.available<200Mi@all' --wait"
  }

  provisioner "local-exec" {
    when    = destroy
    command = "k3d cluster delete ${self.triggers.cluster_name}"
  }
}

output "cluster_info" {
  value = "Cluster '${var.cluster_name}' provisioned with 1 server + 2 agents on port 8080"
}
