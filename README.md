# terraform-aws-secrets

A Terraform module for AWS secrets infrastructure.

## Usage

```hcl
module "secrets" {
  source = "summit-enterprise/secrets/aws"
  version = "1.0.0"
  
  # Add your variables here
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| aws | ~> 5.0 |

## License

MIT
