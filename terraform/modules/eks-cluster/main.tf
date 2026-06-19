module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"

  name = "${var.environment}-platform-vpc"
  cidr = var.vpc_cidr

  azs              = var.azs
  private_subnets  = var.private_subnets
  public_subnets   = var.public_subnets
  enable_nat_gateway = true
  single_nat_gateway = var.single_nat_gateway

  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(var.tags, {
    Environment = var.environment
    ManagedBy   = "terraform"
  })
}

# The OIDC provider hostpath is required to bind IAM roles to exact Kubernetes service accounts.
locals {
  oidc_provider_hostpath = replace(module.eks.cluster_oidc_issuer_url, "https://", "")
}

# IRSA role for External Secrets: read from Secrets Manager without static AWS credentials in-cluster.
data "aws_iam_policy_document" "external_secrets_assume_role" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [module.eks.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider_hostpath}:sub"
      values = [
        "system:serviceaccount:${var.external_secrets_namespace}:${var.external_secrets_service_account_name}"
      ]
    }
  }
}

resource "aws_iam_role" "external_secrets_irsa" {
  name               = "${var.environment}-external-secrets-irsa"
  assume_role_policy = data.aws_iam_policy_document.external_secrets_assume_role.json

  tags = merge(var.tags, {
    Environment = var.environment
    ManagedBy   = "terraform"
  })
}

# Permissions are intentionally read-only for secrets retrieval and KMS decrypt.
data "aws_iam_policy_document" "external_secrets_permissions" {
  statement {
    actions = [
      "secretsmanager:GetResourcePolicy",
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret",
      "secretsmanager:ListSecrets",
      "kms:Decrypt"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "external_secrets_permissions" {
  name   = "${var.environment}-external-secrets-permissions"
  role   = aws_iam_role.external_secrets_irsa.id
  policy = data.aws_iam_policy_document.external_secrets_permissions.json
}

data "aws_iam_policy_document" "ebs_csi_assume_role" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [module.eks.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider_hostpath}:sub"
      values = [
        "system:serviceaccount:${var.ebs_csi_namespace}:${var.ebs_csi_service_account_name}"
      ]
    }
  }
}

resource "aws_iam_role" "ebs_csi_irsa" {
  name               = "${var.environment}-ebs-csi-irsa"
  assume_role_policy = data.aws_iam_policy_document.ebs_csi_assume_role.json

  tags = merge(var.tags, {
    Environment = var.environment
    ManagedBy   = "terraform"
  })
}

resource "aws_iam_role_policy_attachment" "ebs_csi_managed_policy" {
  role       = aws_iam_role.ebs_csi_irsa.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
}

# IRSA role for ingress controller to create/manage AWS load balancer resources.
data "aws_iam_policy_document" "ingress_assume_role" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [module.eks.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider_hostpath}:sub"
      values = [
        "system:serviceaccount:${var.ingress_namespace}:${var.ingress_service_account_name}"
      ]
    }
  }
}

resource "aws_iam_role" "ingress_irsa" {
  name               = "${var.environment}-ingress-controller-irsa"
  assume_role_policy = data.aws_iam_policy_document.ingress_assume_role.json

  tags = merge(var.tags, {
    Environment = var.environment
    ManagedBy   = "terraform"
  })
}

# Broad permissions here are a starting point; tighten to least-privilege once controller scope is finalized.
data "aws_iam_policy_document" "ingress_permissions" {
  statement {
    actions = [
      "acm:DescribeCertificate",
      "acm:ListCertificates",
      "ec2:AuthorizeSecurityGroupIngress",
      "ec2:CreateSecurityGroup",
      "ec2:CreateTags",
      "ec2:DeleteSecurityGroup",
      "ec2:DeleteTags",
      "ec2:Describe*",
      "ec2:ModifySecurityGroupRules",
      "elasticloadbalancing:*",
      "iam:CreateServiceLinkedRole",
      "iam:GetServerCertificate",
      "iam:ListServerCertificates",
      "waf-regional:GetWebACLForResource",
      "waf-regional:GetWebACL",
      "waf-regional:AssociateWebACL",
      "waf-regional:DisassociateWebACL",
      "wafv2:GetWebACLForResource",
      "wafv2:GetWebACL",
      "wafv2:AssociateWebACL",
      "wafv2:DisassociateWebACL"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "ingress_permissions" {
  name   = "${var.environment}-ingress-controller-permissions"
  role   = aws_iam_role.ingress_irsa.id
  policy = data.aws_iam_policy_document.ingress_permissions.json
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  cluster_endpoint_public_access = var.cluster_endpoint_public_access

  # IRSA is enabled so add-ons can use short-lived IAM credentials via service accounts.
  enable_irsa = true

  eks_managed_node_groups = {
    default = {
      desired_size = var.node_desired_size
      min_size     = var.node_min_size
      max_size     = var.node_max_size

      instance_types = var.node_instance_types
      capacity_type  = "ON_DEMAND"
    }
  }

  tags = merge(var.tags, {
    Environment = var.environment
    ManagedBy   = "terraform"
  })
}
