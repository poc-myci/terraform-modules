# terraform-modules

The infrastructure that an app on the [delivery platform](https://github.com/poc-myci/delivery) may ask for. An app's own Terraform can use only these modules, each at an exact version.

```hcl
# infra/main.tf in the app repo
module "uploads" {
  source   = "git::https://github.com/poc-myci/terraform-modules.git//s3-bucket?ref=v1.0.0"
  platform = var.platform # filled in by the delivery platform
  name     = "uploads"
}

output "bucket_arn" { value = module.uploads.arn }
```

| Module | Makes | Outputs |
| --- | --- | --- |
| `s3-bucket` | A private bucket that keeps old versions | `arn`, `name` |

## Release a version

After the merge, run `git tag v1.2.3 origin/main && git push origin v1.2.3`. A tag can never be moved or deleted, because approvers have seen what that version does. Outputs end up in a public repo, so a module must not have a secret as an output.
