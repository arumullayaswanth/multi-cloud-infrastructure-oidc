output "vpc_id" { value = module.vpc.vpc_id }
output "ec2_private_ip" { value = module.ec2.private_ip }
output "eks_cluster_name" { value = module.eks.cluster_name }
output "s3_bucket" { value = module.s3.bucket_id }
output "rds_endpoint" { value = module.rds.endpoint }
output "ecr_repository_url" { value = module.ecr.repository_url }
output "database_secret_arn" { value = module.secrets.secret_arn }
