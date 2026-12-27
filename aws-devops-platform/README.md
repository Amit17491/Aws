# aws-devops-platform

A small end-to-end DevOps project: **Terraform** builds an AWS stack, **Jenkins** runs the
pipeline, a **Helm** chart runs the app on **Kubernetes** (kind), and **Prometheus + Grafana +
Alertmanager** monitor it.

## Architecture
```
Developer -> GitHub -> Jenkins (fmt, validate, plan, approve, apply)
                          |
                          v
   AWS: ALB -> Auto Scaling Group (EC2, Docker) -> [optional RDS]   (+ optional Route 53 record)

   Local K8s (kind): Helm chart -> StatefulSet (2 pods, PVC) + Service
   Monitoring: Prometheus scrapes app and node exporter -> Alertmanager; Grafana dashboards
```

## Layout
| Path | Purpose |
|---|---|
| `app/` | Flask app with `/health` and Prometheus `/metrics`, plus Dockerfile |
| `terraform/` | VPC lookups, ALB, Auto Scaling Group, scaling policy, optional RDS and Route 53 |
| `Jenkinsfile`, `jenkins/` | CI/CD pipeline and Jenkins in Docker |
| `ansible/` | Example hardening playbook, linted in CI |
| `k8s/` | kind config and Helm chart (StatefulSet, PVC, Service) |
| `monitoring/` | Prometheus, Alertmanager, Grafana and node exporter via compose |

## Quick start

### 1. Build and run the app
```bash
docker build -t demo-app:latest app/
docker run -p 8080:8080 demo-app:latest   # curl localhost:8080
```

### 2. Kubernetes with Helm (kind)
```bash
kind create cluster --config k8s/kind/kind-config.yaml
kind load docker-image demo-app:latest
helm install demo k8s/helm/demo-app
kubectl get statefulset,pvc,pods
curl localhost:30080
```

### 3. Monitoring
```bash
cd monitoring && docker compose up -d
# Prometheus http://localhost:9090  Alertmanager :9093  Grafana :3000 (admin / change-me)
```
Import Grafana dashboard ID 1860 (Node Exporter Full) and build a panel for `demo_requests_total`.

### 4. AWS with Terraform
Push the image to a registry (for example GHCR), then:
```bash
cd terraform
cp example.tfvars my.tfvars   # edit docker_image
terraform init && terraform plan -var-file=my.tfvars
terraform apply -var-file=my.tfvars
curl http://$(terraform output -raw alb_dns_name)
terraform destroy -var-file=my.tfvars    # always clean up
```
Free-tier note: ALB and RDS are not free. Set a billing alarm and destroy after testing.

### 5. Jenkins
See `jenkins/README.md`. The pipeline runs fmt, validate and plan, then waits for manual
approval before apply or destroy.

## Design decisions
- Default VPC to avoid NAT gateway cost; production would use a custom VPC with private subnets.
- Instance metadata v2 enforced (`http_tokens = required`); RDS is private and reachable only from the app security group.
- Target-tracking scaling on average CPU (60%).
- Remote state (S3 + DynamoDB locking) is stubbed in `versions.tf`.

## What I would add in production
HTTPS with ACM, WAF, private subnets and NAT, secrets in AWS Secrets Manager, image scanning,
blue/green or rolling deploys via ASG instance refresh, Argo CD for the Kubernetes side, and
CloudWatch alarms alongside Prometheus.

## Roadmap
- [ ] Phase 1 Terraform on AWS verified
- [ ] Phase 2 Jenkins pipeline green
- [ ] Phase 3 Helm on kind verified
- [ ] Phase 4 Alerts firing and dashboard screenshot added
