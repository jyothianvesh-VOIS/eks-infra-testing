# Amazon EKS cluster with custom inline IAM policies

This Terraform configuration creates a VPC across three Availability Zones, one
NAT gateway, an EKS cluster, and an EKS-managed EC2 node group with three
`t3.large` workers by default. The cluster, node group, IAM roles, and inline
role policies are declared as separate Terraform resources; the EKS module and
AWS-managed IAM policy attachments are not used. Nodes run in private subnets.
The Kubernetes API has private access and public access restricted to the
Terraform runner's detected public IP by default.

## Prerequisites

- Terraform 1.5.7 or later
- AWS credentials authorized to create EKS, EC2/VPC, IAM roles and inline role
  policies, and CloudWatch resources, and to pass the EKS roles to the service
- `kubectl`
- An AWS region with at least three available Availability Zones and capacity
  for three `t3.large` instances

The AWS identity running Terraform must be authorized separately from the
cluster and node roles defined here. An explicit deny, including the
`AWSCompromisedKeyQuarantineV4` deny reported for the `Prod` user, overrides any
allow policy and must be resolved by your AWS administrator before `apply`.

## Configure and deploy

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. By default, Terraform detects the public IP of the machine running Terraform
   and restricts API access to that IP. Optionally set
   `cluster_endpoint_public_access_cidrs` in `terraform.tfvars` to override it.
3. Optionally set `kubernetes_version`; it defaults to `1.37`.
4. Configure an authorized AWS identity and select the intended profile.
5. Run:

   ```sh
   terraform init
   terraform fmt -check
   terraform validate
   terraform plan
   terraform apply
   ```

Review the plan carefully before approving `terraform apply`. This configuration
replaces the former EKS module resources. A `moved` block preserves the existing
EKS CloudWatch log group; the old module-managed security groups are planned for
removal because the explicit EKS resources use EKS-managed security groups.
Review those changes before applying. EKS, EC2, NAT Gateway, and CloudWatch
resources incur AWS charges. The single NAT
Gateway lowers cost compared with one per Availability Zone, but is a single
point of egress failure.

After apply, configure `kubectl` using the `configure_kubectl` output, then
check the nodes:

```sh
terraform output -raw configure_kubectl
kubectl get nodes
```

Terraform state contains infrastructure details. Keep it private and do not
commit `terraform.tfstate` or `terraform.tfvars`.

## Clean up

When you no longer need the cluster, run `terraform destroy` and review the
proposed deletions before approving. This removes the EKS cluster, node group,
VPC, and related resources managed by this configuration.
