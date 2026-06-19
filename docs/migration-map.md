# Migration Map From Source Repository

## Platform Manifests

Move into `platform/k8s/base/` and then customize per environment overlays:

- storageclass-gp3-csi.yaml
- secretstore-aws-secretsmanager.yaml
- externalsecrets.yaml

Shared runtime services are migrated to Helm charts in `platform/helm/` with per-env values in `platform/helm-values/`:

- postgres
- rabbitmq
- redis

## Observability Manifests

Move into `observability/base/` and customize overlays:

- otel-gateway-configmap.yaml
- collector-gateway-deployment.yaml
- otel-agent-configmap.yaml
- collector-agent-daemonset.yaml
- loki-config.yaml
- loki-statefulset.yaml
- prometheus-config.yaml
- prometheus-deployment.yaml
- grafana-datasources.yaml
- grafana-dashboard-providers.yaml
- grafana-dashboards.yaml
- grafana-deployment.yaml

## Workflows Split

- Source `.github/workflows/cd.yml` -> this repo `.github/workflows/infra-deploy.yml`
- Source `.github/workflows/ci.yml` -> this repo `.github/workflows/infra-ci.yml`
- App image build/deploy workflow remains in app source repo.
