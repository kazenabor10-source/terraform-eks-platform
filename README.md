# terraform-eks-platform

Terraform modules for an EKS platform on AWS, with separate dev and prod environments, tests that run without an AWS account, and a GitHub Actions pipeline that uses no stored AWS keys.

This is a reference implementation. The tests use a mocked AWS provider, so run it in a sandbox account before you rely on it.

## Layout

| Path | Purpose |
| --- | --- |
| `bootstrap/` | Run once per account: state bucket and CI roles |
| `environments/dev`, `environments/prod` | One state file each; only the values differ |
| `modules/platform` | Joins the network and the cluster |
| `modules/network` | VPC, subnets, NAT, flow logs, S3 endpoint |
| `modules/eks` | Cluster, access entries, add-ons, node groups |
| `modules/pod-identity` | A least-privilege IAM role for one service account |
| `modules/ci-oidc` | GitHub OIDC roles: one for plan, one per environment for apply |

## Design choices

- **AZs are an input, not a lookup.** Each AZ's position decides its CIDRs. With a data source, a new AWS zone could shift the list and replace subnets.
- **Pods cannot use node credentials.** IMDSv2 is required with a hop limit of 1, and the CNI policy is attached to the CNI pod instead of the node.
- **No hidden admin.** The role that creates the cluster gets no Kubernetes access. Admins are listed explicitly, and an empty list is rejected.
- **The API endpoint is private by default,** and `0.0.0.0/0` fails validation.
- **Pull requests can plan but not apply.** The plan role can write only lock files, and apply roles trust only an approved GitHub environment.
- **Dev is cheap and prod is resilient.** Dev has one NAT gateway and Spot nodes. Prod has a NAT gateway per AZ and on-demand nodes.

The reasoning is in [docs/adr](docs/adr).

## Run the checks

You need [OpenTofu](https://opentofu.org) 1.10+ or Terraform 1.10+, and [TFLint](https://github.com/terraform-linters/tflint).

```sh
make check            # format, validate, lint, test
make check TF=terraform
```

## Deploy

1. Create the state bucket and CI roles with admin credentials:

   ```sh
   cd bootstrap
   tofu init
   tofu apply -var name=acme -var repository=kazenabor10-source/terraform-eks-platform
   ```

   This state stays local. Store it somewhere safe, or add an S3 backend and run `tofu init -migrate-state`.

2. Create the GitHub environments `dev` and `prod`. **Add required reviewers to `prod`**, because that is the only gate before a prod apply.

3. Set these GitHub variables:

   | Variable | Scope | Value |
   | --- | --- | --- |
   | `AWS_REGION` | repository | `ca-central-1` |
   | `TF_STATE_BUCKET` | repository | `state_bucket` output |
   | `AWS_PLAN_ROLE_ARN` | repository | `plan` role from `ci_role_arns` |
   | `AWS_APPLY_ROLE_ARN` | each environment | matching `apply-*` role |
   | `ADMIN_PRINCIPAL_ARNS` | repository | JSON list, e.g. `["arn:aws:iam::111122223333:role/platform-admin"]` |

4. Commit provider lock files so every machine uses the same provider build:

   ```sh
   tofu -chdir=environments/dev providers lock -platform=linux_amd64 -platform=darwin_arm64
   ```

5. Merge to `main`. Dev applies first, then prod waits for approval.

NAT gateways, the EKS control plane and nodes all cost money while running. Destroy sandbox environments when you finish.

## Upgrade Kubernetes

Change `kubernetes_version` by one minor version in dev, then prod. Add-on versions follow the cluster version. Check for removed APIs in your workloads first.

## Known limits

- The apply roles default to `PowerUserAccess` plus `IAMFullAccess`, which is close to admin. Narrow `apply_policy_arns` once your resource set is stable.
- Prod is planned again at apply time. The approver reviews the plan from the pull request, so avoid leaving approvals open while other changes merge.
- Single region, with no disaster recovery.
