module "vpc" {
  source = "../../modules/vpc"

  project_name             = var.project_name
  environment              = var.environment
  vpc_cidr                 = var.vpc_cidr
  availability_zones       = var.availability_zones
  public_subnet_cidrs      = var.public_subnet_cidrs
  private_app_subnet_cidrs = var.private_app_subnet_cidrs
  private_db_subnet_cidrs  = var.private_db_subnet_cidrs
  enable_nat_instance      = var.enable_nat_instance
  nat_instance_type        = var.nat_instance_type
}

module "s3" {
  source = "../../modules/s3"

  project_name = var.project_name
  environment  = var.environment
}

module "sqs" {
  source = "../../modules/sqs"

  project_name = var.project_name
  environment  = var.environment
}

module "security" {
  source = "../../modules/security"

  project_name     = var.project_name
  environment      = var.environment
  vpc_id           = module.vpc.vpc_id
  app_port         = var.app_port
  media_bucket_arn = module.s3.bucket_arn
  sqs_queue_arn    = module.sqs.queue_arn
}

module "rds" {
  source = "../../modules/rds"

  project_name          = var.project_name
  environment           = var.environment
  private_db_subnet_ids = module.vpc.private_db_subnet_ids
  rds_security_group_id = module.security.rds_security_group_id
  db_instance_class     = var.db_instance_class
  db_name               = var.db_name
  db_username           = var.db_username
}

module "compute" {
  source = "../../modules/compute"

  project_name              = var.project_name
  environment               = var.environment
  vpc_id                    = module.vpc.vpc_id
  public_subnet_ids         = module.vpc.public_subnet_ids
  private_app_subnet_ids    = module.vpc.private_app_subnet_ids
  alb_security_group_id     = module.security.alb_security_group_id
  app_security_group_id     = module.security.app_security_group_id
  app_instance_profile_name = module.security.app_instance_profile_name
  app_port                  = var.app_port
  app_instance_type         = var.app_instance_type
  image_tag                 = var.image_tag
  asg_min_size              = var.asg_min_size
  asg_desired_capacity      = var.asg_desired_capacity
  asg_max_size              = var.asg_max_size
  ssm_db_prefix             = module.rds.ssm_parameter_prefix
  s3_bucket_name            = module.s3.bucket_name
  sqs_queue_url             = module.sqs.queue_url
}

module "monitoring" {
  source = "../../modules/monitoring"

  project_name            = var.project_name
  environment             = var.environment
  alb_arn_suffix          = module.compute.alb_arn_suffix
  target_group_arn_suffix = module.compute.target_group_arn_suffix
  asg_name                = module.compute.asg_name
}

module "lambda" {
  source = "../../modules/lambda"

  project_name             = var.project_name
  environment              = var.environment
  lambda_role_arn          = module.security.lambda_iam_role_arn
  private_app_subnet_ids   = module.vpc.private_app_subnet_ids
  lambda_security_group_id = module.security.lambda_security_group_id
  sqs_queue_arn            = module.sqs.queue_arn
  ssm_db_prefix            = module.rds.ssm_parameter_prefix
  source_dir               = "${path.module}/../../../lambda/order_processor/build"
}
