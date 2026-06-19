# Platform Infra Repository

This repository owns platform lifecycle, cluster infrastructure, shared services, and observability.

## What this repo manages

- Terraform-based AWS foundations for EKS (networking, IAM/IRSA, EKS cluster baseline).
- Argo CD bootstrap and app-of-apps for platform and observability.
- Platform controllers and shared runtime dependencies.
- Observability stack and dashboards.

## Repository Layout

- `terraform/`
  - `modules/`
  - `environments/dev/`
  - `environments/prod/`
- `argocd/bootstrap/`
- `argocd/projects/`
- `argocd/applications/platform/dev/`
- `argocd/applications/platform/prod/`
- `platform/k8s/base/`
- `platform/k8s/overlays/dev/`
- `platform/k8s/overlays/prod/`
- `observability/base/`
- `observability/overlays/dev/`
- `observability/overlays/prod/`
- `helm/`

## Bootstrap Flow

1. Run Terraform for target environment.
2. Install Argo CD with Helm values from `helm/argocd`.
3. Apply Argo bootstrap application from `argocd/bootstrap/`.
4. Argo reconciles platform and observability applications.

## Current Migration Mapping

See `docs/migration-map.md` for mapping from the source repository paths to target infra paths.

## Security Rules

- Do not commit plaintext production secrets.
- Cloud secret manager is source of truth.
- External Secrets syncs cloud secrets into Kubernetes Secrets.

## Authoring Rule

- Keep concise comments in Terraform and Kubernetes manifests that explain intent and ownership boundaries.
