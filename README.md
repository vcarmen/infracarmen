# Muyu AWS DevOps Workshop

In this workshop, you will deploy an invoice application to AWS, generate
activity, and view its metrics in CloudWatch. Start in the repository root and
complete the sections in order: each stage builds on the one before it.

Terraform asks for confirmation before `apply` and `destroy` make changes.

## 1. Network and database

Start by creating the foundation: a VPC, subnets, security groups, and a
PostgreSQL database. Later stages use this infrastructure.

```bash
cd 01-network-database
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform apply
cd ..
```

## 2. Application service

Next, deploy the invoice application. This creates the public load balancer,
ECS service, and application log group, using the network and database from
step 1.

```bash
cd 02-application-service
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform apply
cd ..
```

## Generate activity

Once the application service is running, open a second terminal in the
repository root and start the activity generator. It sends synthetic requests
and creates sample invoices, so the dashboard has useful data to display.
Leave it running for the next step.

```bash
bash scripts/generate-activity.sh
```

## 3. Observability

Create the CloudWatch dashboard. It brings together application, load balancer,
ECS, and database metrics so you can see the effect of the generated activity.
CloudWatch metrics may take a few minutes to appear.

```bash
cd 03-observability
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform apply
terraform output -raw dashboard_url
```

## Cleanup

When you finish, stop the activity generator with `Ctrl-C`. From
`03-observability`, destroy the stages in reverse order.

```bash
terraform destroy
cd ../02-application-service
terraform destroy
cd ../01-network-database
terraform destroy
```
