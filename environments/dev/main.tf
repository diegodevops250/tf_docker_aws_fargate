module "vpc" {
  source  = "../../modules/vpc"
  project = var.project
  env     = "dev"
  cidr    = var.cidr
}

module "alb" {
  source         = "../../modules/alb"
  project        = var.project
  env            = "dev"
  vpc_id         = module.vpc.vpc_id
  public_subnets = module.vpc.public_subnets
}

module "rds" {
  source               = "../../modules/rds"
  project              = var.project
  env                  = "dev"
  vpc_id               = module.vpc.vpc_id
  private_subnets      = module.vpc.private_subnets
  db_engine            = "postgres"
  db_instance_class    = "db.t3.micro"
  db_name              = "tp_dev"
  db_username          = "tp_admin"
  db_allocated_storage = 20
  multi_az             = false
}

