output "cluster_name" {
  value = module.eks.cluster_name
}

output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "cluster_security_group_id" {
  value = module.eks.cluster_security_group_id
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "cluster_oidc_issuer_url" {
  value = module.eks.cluster_oidc_issuer_url
}

output "external_secrets_irsa_role_arn" {
  value = aws_iam_role.external_secrets_irsa.arn
}

output "ebs_csi_irsa_role_arn" {
  value = aws_iam_role.ebs_csi_irsa.arn
}

output "ingress_irsa_role_arn" {
  value = aws_iam_role.ingress_irsa.arn
}
