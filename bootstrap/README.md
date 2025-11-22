# bootstrap

State bucket + DynamoDB lock table for the remote backend. Run once per env before
anything else, because the env configs point their `backend "s3"` at these.

```
terraform init
terraform apply -var environment=dev
terraform apply -var environment=prod
```

State for this stays local (`terraform.tfstate` in this dir) - it's the one thing
that can't live in the remote backend it creates.
