# flask-app-ecs

Simple Flask app, packaged as a Docker image and deployed to Amazon EKS with Terraform and GitHub Actions.

## Layout

| Path | What it is |
| --- | --- |
| `app.py`, `run.py`, `Dockerfile` | Flask app; the image runs gunicorn as a non-root user on port 8080 |
| `tests/`, `pytest.ini`, `requirements-dev.txt` | pytest unit tests and dev dependencies |
| `.github/workflows/ci.yml` | PRs/main: unit tests, build + smoke-test image, validate manifests, `terraform fmt/validate` |
| `terraform/bootstrap` | One-time stack: S3 state bucket, GitHub OIDC provider, IAM roles for CI/CD |
| `terraform/eks` | VPC (3 AZs, public/private subnets, NAT), EKS cluster + managed node group, ECR repo, app namespace |
| `k8s/` | Kustomize manifests: Deployment, LoadBalancer Service (NLB), PodDisruptionBudget |
| `.github/workflows/terraform.yml` | PRs: `terraform plan` (read-only role). `main`: `terraform apply` |
| `.github/workflows/deploy.yml` | `main`: build, push to ECR (tag = commit SHA), `kubectl apply -k`, wait for rollout |

GitHub Actions authenticates to AWS with OIDC; there are no long-lived AWS keys.

| Role | Assumable from | AWS permissions | Kubernetes access |
| --- | --- | --- | --- |
| `flask-app-github-terraform-plan` | pull requests | `ReadOnlyAccess` + state bucket | cluster view |
| `flask-app-github-terraform-apply` | `production` environment | `AdministratorAccess` | cluster admin |
| `flask-app-github-deploy` | `production` environment | ECR push, `eks:DescribeCluster` | edit in `flask-app` namespace |

## Setup

Prerequisites: Terraform >= 1.10, AWS CLI, an AWS account with admin credentials, `gh` CLI.

1. **Bootstrap** (once, from your machine, local state):

   ```bash
   cd terraform/bootstrap
   terraform init
   terraform apply            # set -var create_github_oidc_provider=false if the account already has it
   terraform output -raw github_variables_commands | bash
   ```

   This sets the repo variables `AWS_REGION`, `TF_STATE_BUCKET`, `AWS_TF_PLAN_ROLE_ARN`, `AWS_TF_APPLY_ROLE_ARN`, `AWS_DEPLOY_ROLE_ARN`.
   Keep `terraform.tfstate` from this directory somewhere safe. Until these variables exist, the AWS jobs (plan, apply, deploy) are skipped.

   The same commands create the `production` environment and restrict it to the `main` branch. This matters: the apply and deploy roles trust any job running in `production`, so the branch restriction is what stops other branches from assuming them.

2. **Optional:** in Settings → Environments → `production`, add required reviewers to get a manual approval before every apply/deploy.

3. **Merge to `main`.** The Terraform workflow creates the VPC, EKS cluster (~15 min) and ECR repo. When it succeeds the Deploy workflow builds the image, pushes it to ECR and rolls it out. The app URL (NLB hostname) is printed in the Deploy job summary.

   The first Deploy triggered directly by the push fails because the cluster doesn't exist yet; the run triggered after Terraform finishes succeeds.

### Access the cluster from your machine

Add your IAM ARN to `cluster_admin_principal_arns` in `terraform/eks` (via a PR), then:

```bash
aws eks update-kubeconfig --region ap-south-1 --name flask-app
kubectl -n flask-app get pods,svc
```

### Run Terraform locally

```bash
cd terraform/eks
cp backend.hcl.example backend.hcl   # fill in the bucket name from the bootstrap output
terraform init -backend-config=backend.hcl
terraform plan
```

## Endpoints

| Method | Path      | Response                             |
|--------|-----------|--------------------------------------|
| GET    | `/`       | `200` – welcome message (plain text) |
| GET    | `/health` | `200` – `{"status": "ok"}` (JSON), used by the Docker `HEALTHCHECK` and Kubernetes probes |

## Run the app locally

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements-dev.txt   # runtime deps + pytest

python run.py                         # Flask dev server on http://localhost:8080
curl -i localhost:8080/health
```

`run.py` reads `HOST` (default `0.0.0.0`), `PORT` (default `8080`) and `FLASK_DEBUG` (`1` enables debug mode; never in production).

## Run the tests

```bash
source .venv/bin/activate
pytest -v
```

Tests live in `tests/test_app.py` and use Flask's test client (no server needed). CI runs them on every PR.

## Build and run with Docker

```bash
docker build -t flask-app .
docker run --rm -d --name flask-app -p 8080:8080 flask-app
curl -i localhost:8080/health
docker inspect --format '{{.State.Health.Status}}' flask-app   # -> healthy
```

The image is a multi-stage build on `python:3.12-slim`: dependencies are installed into a virtualenv in the builder stage, and the runtime stage contains only that virtualenv and `app.py`. It runs gunicorn as UID `10001` on port `8080` (override with `-e PORT=...`, workers with `-e GUNICORN_WORKERS=...`) and defines a `HEALTHCHECK` against `/health`.

## Cost and teardown

The defaults (EKS control plane, 2 × t3.medium, 1 NAT gateway, 1 NLB) cost roughly USD 200/month. To remove everything:

```bash
kubectl delete -k k8s                 # deletes the load balancer first
cd terraform/eks && terraform destroy
```

The bootstrap stack's state bucket has `prevent_destroy` set; remove it from `terraform/bootstrap/main.tf` before destroying that stack.
