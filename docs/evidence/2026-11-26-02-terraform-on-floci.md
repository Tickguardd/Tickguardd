# Evidence 02: Terraform modules applied to Floci (2026-11-26 16:06)

Modules: `s3-state`, `ecr`. Environment: `environments/local` (AWS provider ~> 6.0, endpoints pointed at Floci).

## Terraform outputs
```
ecr_repositories = {
  "backend" = "000000000000.dkr.ecr.eu-west-2.localhost:4566/tickguard/backend"
  "frontend" = "000000000000.dkr.ecr.eu-west-2.localhost:4566/tickguard/frontend"
}
state_bucket = "tickguard-tfstate-local"
```

## Re-plan check (should be no changes)
```

Terraform has compared your real infrastructure against your configuration
and found no differences, so no changes are needed.
```

## Verified in Floci
```
2026-11-26 15:57:24 tickguard-tfstate-local
{
    "Status": "Enabled"
}
-------------------------------------
|       DescribeRepositories        |
+---------------------+-------------+
|  tickguard/backend  |  IMMUTABLE  |
|  tickguard/frontend |  IMMUTABLE  |
+---------------------+-------------+
```
