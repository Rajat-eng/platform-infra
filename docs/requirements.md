# Required Inputs To Go Live

## AWS and Accounts

- AWS account IDs for dev and prod.
- Route53 hosted zone IDs for environment domains.
- ACM certificate strategy (regional/alb) and ownership model.
- S3 bucket + DynamoDB table for Terraform remote state and locking.

## IAM and Access

- GitHub OIDC trust for infra deploy workflow.
- IAM role ARNs for CI to run Terraform plan/apply.
- IRSA roles and policy boundaries for:
  - External Secrets operator
  - EBS CSI driver
  - Ingress controller
  - Observability collectors (if writing to cloud endpoints)

## Networking

- VPC CIDR ranges for dev and prod.
- Public/private subnet CIDRs and AZ mapping.
- NAT and egress policy (single NAT vs per-AZ).
- Allowed ingress CIDRs for cluster endpoints.

## Kubernetes Platform Decisions

- EKS version and upgrade policy.
- Node group strategy (managed node groups, labels/taints).
- Ingress standard (nginx vs alb controller).
- Shared services policy for postgres/rabbitmq/redis (shared vs app-owned).

## Secrets and Config

- Secret naming contract by service and environment.
- External Secrets refresh interval and failure policy.
- KMS key strategy for secret manager and EKS encryption.

## Observability

- Metrics/logs/trace retention policies.
- Storage classes and PV sizes for Prometheus/Loki.
- Grafana auth method and admin bootstrap path.
- Alert routing (PagerDuty/Slack/Email).

## Delivery and Governance

- Branch protections and required reviews on this repo.
- Argo CD RBAC and project-level destinations.
- Promotion model (dev -> prod) and approval gates.
