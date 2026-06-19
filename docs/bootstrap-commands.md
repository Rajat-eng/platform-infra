# Bootstrap Commands

## 1) Terraform apply

```bash
cd terraform/environments/dev
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

## 2) Install Argo CD via Helm

```bash
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update
kubectl create namespace argocd
helm upgrade --install argocd argo/argo-cd -n argocd -f helm/argocd/values-dev.yaml
```

## 3) Install External Secrets via Argo app

```bash
kubectl apply -f argocd/projects/platform-project.yaml
kubectl apply -f argocd/bootstrap/helm-apps-dev.yaml
```

## 4) Bootstrap Argo applications

```bash
kubectl apply -f argocd/bootstrap/root-app-dev.yaml
```
