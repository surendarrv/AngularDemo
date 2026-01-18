output "vpc_id" {
  description = "VPC ID for the AppStream environment."
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs used by AppStream."
  value       = aws_subnet.public[*].id
}

output "appstream_security_group_id" {
  description = "Security group ID for AppStream resources."
  value       = aws_security_group.appstream.id
}

output "installers_bucket_name" {
  description = "S3 bucket name for PowerBuilder installers."
  value       = aws_s3_bucket.installers.id
}

output "image_builder_name" {
  description = "Image builder name for PowerBuilder installation."
  value       = var.create_image_builder ? aws_appstream_image_builder.powerbuilder[0].name : null
}

output "stack_name" {
  description = "AppStream stack name."
  value       = aws_appstream_stack.main.name
}

output "fleet_name" {
  description = "AppStream fleet name when appstream_image_name is set."
  value       = local.create_fleet ? aws_appstream_fleet.main[0].name : null
}
