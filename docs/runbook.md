# runbook

## first-time setup (per env)

State lives in S3 with a DynamoDB lock. That bucket + table have to exist before
the env config's `backend "s3"` can init, so they come from `bootstrap/` first:

```
cd bootstrap
terraform init
terraform apply -var environment=dev
```

Then the env itself:

```
cd ../environments/dev
terraform init      # picks up the s3 backend
terraform apply
```

prod is the same with `environment=prod` / `environments/prod`.

## day-to-day

- changes go through a PR - `terraform-plan.yml` posts the plan as a comment.
- merge to main applies dev automatically. prod is a manual `workflow_dispatch`
  and waits on the `production` environment's required reviewers.

## drift

`drift.yml` runs `terraform plan -detailed-exitcode` every Monday. Exit code 2
means something changed outside terraform - it opens an issue tagged `drift`.
Either import the manual change or apply to revert it.

## destroying something

The plan workflow fails if a PR's plan would delete any resource. That's on
purpose. To actually remove something, label the PR `allow-destroy` and the guard
steps aside. The state bucket has `prevent_destroy` so it won't go even then -
empty and delete it by hand if you really mean it.

## state recovery

The state bucket is versioned. If a bad apply corrupts state, roll the object
back to a previous version in S3 and re-init.
