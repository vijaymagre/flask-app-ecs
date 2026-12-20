# EKS infrastructure (Terraform)

Terraform code that provisions an AWS EKS cluster for this app:

- VPC with public and private subnets across 2–3 AZs, Internet Gateway, NAT gateway(s)
- EKS control plane (private + optionally public API endpoint, KMS-encrypted secrets, IRSA OIDC provider)
- Managed node groups in private subnets
- IAM roles for the control plane and worker nodes
- CloudWatch logging for all control plane log types, with retention

## Layout

```
terraform/
├── modules/                  # Reusable building blocks (no provider config, no state)
│   ├── vpc/                  # VPC, subnets, IGW, NAT, route tables, EKS subnet tags
│   ├── iam/                  # EKS cluster role + worker node role and policy attachments
│   ├── eks/                  # EKS cluster, CloudWatch log group, KMS key, OIDC provider
│   └── node-group/           # One EKS managed node group
└── environments/
    └── dev/                  # Root module: wires the modules together for "dev"
        ├── versions.tf       # Terraform/provider version constraints
        ├── backend.tf        # Remote state example (S3), commented out
        ├── providers.tf      # AWS provider + default tags
        ├── main.tf           # Module calls
        ├── variables.tf      # Inputs with defaults
        ├── outputs.tf        # Cluster endpoint, subnet IDs, kubectl command, ...
        ├── terraform.tfvars.example
        └── tests/plan.tftest.hcl  # Offline plan tests with mocked providers
```

Each module has `main.tf` (resources), `variables.tf` (inputs), `outputs.tf` and `versions.tf`.
To add another environment (e.g. `prod`), copy `environments/dev` and change the variables.

## Prerequisites

- Terraform >= 1.5 (tests need >= 1.7)
- AWS credentials via the standard chain (`aws configure`, AWS SSO, env vars, or a CI role). Never commit keys.
- `kubectl` and AWS CLI v2 to connect to the cluster

## Usage

```bash
cd terraform/environments/dev
cp terraform.tfvars.example terraform.tfvars   # edit values; file is git-ignored

terraform init          # download providers, configure backend
terraform fmt -recursive ../..   # format all .tf files
terraform validate      # static validation of syntax and references
terraform test          # offline plan tests (mocked AWS, no credentials needed)
terraform plan -out=tfplan       # preview changes against your AWS account
terraform apply tfplan  # create the infrastructure (~15 min)

aws eks update-kubeconfig --region <region> --name <cluster_name>
kubectl get nodes

terraform destroy       # tear everything down when finished
```

## Cost and security notes

- Running this costs money: EKS control plane (hourly), NAT gateway (hourly + data), EC2 nodes.
  `terraform destroy` when you are done experimenting.
- `public_access_cidrs` defaults to `0.0.0.0/0`. Set it to your own IP (`x.x.x.x/32`) for anything beyond a lab.
- Set `single_nat_gateway = false` and `az_count = 3` for production high availability.
- Local `terraform.tfstate` can contain sensitive data; use the S3 backend in `backend.tf` for shared use.
