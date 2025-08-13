module "vpc" {
  source = "../../modules/vpc"
  name   = "eks-vpc"
  cidr   = "10.0.0.0/16"
  azs    = ["${var.region}a", "${var.region}b", "${var.region}c"]
}

module "eks" {
  source       = "../../modules/eks"
  cluster_name = var.cluster_name
  vpc_id       = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  public_subnet_ids  = module.vpc.public_subnet_ids
}

module "observability" {
  source = "../../modules/observability"
  depends_on = [module.eks]
}

output "cluster_name" { value = module.eks.cluster_name }
output "region"       { value = var.region }
output "grafana_admin_password" { value = module.observability.grafana_admin_password }
