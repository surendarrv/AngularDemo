# Terraform AppStream 2.0 setup for PowerBuilder

This Terraform configuration provisions the AWS resources needed to build an
AppStream 2.0 image and publish PowerBuilder to users. It creates a VPC with
public subnets, a security group, an S3 installers bucket, an IAM role for the
image builder, an AppStream image builder, and an AppStream stack. The AppStream
fleet is created only after you set the custom image name.

## Requirements

- Terraform 1.5 or newer
- AWS credentials with permissions for AppStream, VPC, S3, and IAM
- PowerBuilder installer media and license

## Quick start

1. Change into the Terraform directory:
   - `cd terraform`
2. Copy the example variables file:
   - `cp terraform.tfvars.example terraform.tfvars`
3. Update required values:
   - `base_image_name` to match the AppStream base image
   - `installers_bucket_name` to a unique S3 bucket name
4. Initialize and apply:
   - `terraform init`
   - `terraform apply`

## Build the PowerBuilder image

1. Open the AppStream console and connect to the image builder.
2. Download the installer from the S3 installers bucket.
3. Install PowerBuilder and apply the license.
4. Run Image Assistant to create the custom image.
5. Update `appstream_image_name` in `terraform.tfvars`.
6. Run `terraform apply` again to create the fleet and association.

## Optional adjustments

- Update `public_subnet_cidrs` and `availability_zones` if you need custom
  networking.
- Change `fleet_type` to `ALWAYS_ON` for always-on sessions.
- Set `create_image_builder = false` after the image is created to stop
  managing the image builder.

## Outputs

- `vpc_id`
- `public_subnet_ids`
- `appstream_security_group_id`
- `installers_bucket_name`
- `image_builder_name`
- `stack_name`
- `fleet_name`
