# TerraGoat — Vulnerable Terraform for OpenTerraScan Testing

**WARNING: This code is intentionally vulnerable. Do NOT deploy to production.**

TerraGoat is a learning and testing resource for [OpenTerraScan](https://github.com/hiteshpatelhp/OpenTerraScan).
Each resource contains deliberate misconfigurations mapped to common security checks.

## Vulnerability Categories

| Category             | Files                          |
|----------------------|-------------------------------|
| S3 Misconfigurations | `aws/s3.tf`, `modules/s3/`    |
| IAM Misconfigurations| `aws/iam.tf`, `modules/iam/`  |
| Network / SG         | `aws/sg.tf`, `modules/networking/` |
| Encryption at Rest   | `aws/rds.tf`, `aws/ec2.tf`    |
| Logging / Monitoring | `aws/cloudtrail.tf`           |
| Secrets / Credentials| `aws/secrets.tf`              |
| GCP Misconfigs       | `gcp/`                        |
| Azure Misconfigs     | `azure/`                      |

## Usage with OpenTerraScan

```bash
openterrascan scan --path ./TerraGoat/aws
openterrascan scan --path ./TerraGoat/gcp
openterrascan scan --path ./TerraGoat/azure
openterrascan scan --path ./TerraGoat --recursive
```
