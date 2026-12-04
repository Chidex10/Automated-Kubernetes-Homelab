# Automated CI/CD & Kubernetes Homelab

An automated, self-healing multi-node Kubernetes homelab provisioned and configured entirely through Infrastructure-as-Code (**Terraform**, **Ansible**, **Kubernetes**, and **GitHub Actions**).

## Architecture

```text
[ Terraform ] ──► [ k3d Multi-Node Cluster ] ──► [ Ansible Playbook ] ──► [ K8s Self-Healing App ]
(Provisions 1      (1 Control Plane +             (Creates Namespace       (3 Replicas, ConfigMap,
 Server + 2 Agents) 2 Worker Nodes in Docker)      & Rolls Out App)         Liveness Probes & :8080)
```

## Tech Stack
- **Terraform (`terraform/main.tf`):** Declaratively provisions a 3-node Kubernetes cluster (`k3d`) with port `8080` ingress routing and custom kubelet disk thresholds.
- **Ansible (`ansible/playbook.yaml`):** Idempotently creates the `homelab` namespace, applies Kubernetes manifests, and verifies rollout readiness.
- **Kubernetes (`k8s/`):** Deploys 3 load-balanced NGINX replicas across worker nodes with custom HTML ConfigMaps, HTTP liveness probes, and Traefik Ingress routing.
- **GitHub Actions (`.github/workflows/validate.yml`):** Automatically validates Terraform syntax, lints Ansible playbooks, and dry-runs Kubernetes manifests on every push.

## Quickstart
```bash
# 1. Provision the 3-node cluster
cd terraform && terraform init && terraform apply -auto-approve

# 2. Deploy the self-healing microservice via Ansible
cd ../ansible && ansible-playbook playbook.yaml

# 3. Verify nodes and pods (Live at http://localhost:8080)
kubectl get nodes && kubectl get pods -n homelab -o wide
```
