# maas-terraform (k8s-maas)

Terraform config for the k8s-maas MAAS instance (part of the managededge "maas" inventory group). Forked from maas-terraform.
create a secret.tfvars file on clone location and add the api and url, bios and admin user information 

## useful commands

### Terrform Init using GitLab state (from Gitlab repo-> Terraform states -> Copy Terraform Init command)
```
export GITLAB_ACCESS_TOKEN=<YOUR-ACCESS-TOKEN>
export TF_STATE_NAME=default
terraform init \
    -backend-config="address=https://gitlab.example.org/api/v4/projects/297/terraform/state/$TF_STATE_NAME" \
    -backend-config="lock_address=https://gitlab.example.org/api/v4/projects/297/terraform/state/$TF_STATE_NAME/lock" \
    -backend-config="unlock_address=https://gitlab.example.org/api/v4/projects/297/terraform/state/$TF_STATE_NAME/lock" \
    -backend-config="username=<YOUR-GITLAB-USERNAME>" \
    -backend-config="password=$GITLAB_ACCESS_TOKEN" \
    -backend-config="lock_method=POST" \
    -backend-config="unlock_method=DELETE" \
    -backend-config="retry_wait_min=5"
```

``` 
terraform plan -var-file="terraform.tfvars" -var-file="secrets.tfvars" # preview changes
terraform apply -var-file="terraform.tfvars" -var-file="secrets.tfvars" # running with extra vars files
```
**only terraform.tfvar gets loaded in automatically**
Command to remove stale hosts
`terraform state rm 'maas_machine.nodes["test01"]'`

Command to show config of host
`terraform state show 'maas_machine.nodes["test01"]'`


Command to add disk without fully reapplying
```
terraform import \
  -var-file="common.tfvars" \
  -var-file="secrets.tfvars" \
  'maas_block_device.boot["test01"]' gxbsct:sda

  terraform import \
  -var-file="common.tfvars" \
  -var-file="secrets.tfvars" \
  'maas_block_device.data["test01"]' gxbsct:sdb
```