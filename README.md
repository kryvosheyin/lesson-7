# Homework: Creating a flexible Terraform module for databases

## Module functionality:

- `use_aurora` = `true` → Aurora Cluster + writer is created;
- `use_aurora` = `false` → one `aws_db_instance` is created;
- In both cases:
- `aws_db_subnet_group` is created;
- `aws_security_group` is created;
- `parameter group` is created with basic parameters (`max_connections`, `log_statement`, `work_mem`);
- `engine`, `engine_version`, `instance_class`, `multi_az` parameters are specified through variables.

## Setting variables

In the root of your project, create a file `terraform.tfvars` with the following variables:

```
github_token = <github_token>
github_username = <github_username>
github_repo_url = "https://github.com/<repo>.git"

rds_password = <rds_password>
rds_username = <rds_username>
rds_database_name = <rds_database_name>
rds_publicly_accessible = true

# true → creates Aurora Cluster + writer
# false → creates a single aws_db_instance
rds_use_aurora = true

rds_multi_az = false
rds_backup_retention_period = "0"
```

Or you can use `terraform.tfvars.example` as an example.

## Environment settings

`region` default `us-east-1`

```
terraform init
terraform plan
terraform apply
```

## kubectl settings

```bash
# Connecting to EKS cluster
aws eks update-kubeconfig --region us-east-1 --name <your_cluster_name>

# Check access
kubectl get nodes

# or check services in cluster:
kubectl get svc -A
```

![bash](./assets/bash.png) ![jenkins](./assets/jenkins.png)

## Removing resources

```bash
terraform destroy
```

## Remote backend settings

After initial deployment to enable remote backend:

1. Uncomment the backend configuration block in `backend.tf`.

2. Run `terraform init` with the option to reconnect the backend:

```bash
terraform init -reconfigure
```

## Rebuild

1. Comment out the backend configuration in `backend.tf`.
2. Run `terraform init`.
3. Apply the configuration `terraform apply`.
4. Uncomment the backend and run `terraform init -reconfigure`.
