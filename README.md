terraform-project/
├── main.tf                # Entry point: define backend, providers, módulos
├── variables.tf           # Variables globales
├── outputs.tf             # Outputs globales
├── environments/
│   ├── dev/
│   │   ├── main.tf        # Configuración específica para dev
│   │   └── terraform.tfvars
│   ├── staging/
│   │   ├── main.tf
│   │   └── terraform.tfvars
│   └── prod/
│       ├── main.tf
│       └── terraform.tfvars
└── modules/
    ├── vpc/
    │   ├── main.tf        # VPC, subnets, NAT, IGW
    │   ├── variables.tf
    │   └── outputs.tf
    ├── ecs/
    │   ├── main.tf        # Cluster ECS, servicios Fargate
    │   ├── variables.tf
    │   └── outputs.tf
    ├── alb/
    │   ├── main.tf        # Load Balancer + Target Groups
    │   ├── variables.tf
    │   └── outputs.tf
    ├── rds/
    │   ├── main.tf        # Bases de datos
    │   ├── variables.tf
    │   └── outputs.tf
    └── observability/
        ├── main.tf        # CloudWatch, Logs, Dashboards
        ├── variables.tf
        └── outputs.tf
