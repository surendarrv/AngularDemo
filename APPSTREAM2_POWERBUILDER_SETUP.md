# AppStream 2.0 setup to install PowerBuilder software

This guide outlines a repeatable process to build an Amazon AppStream 2.0 image
that includes PowerBuilder and to publish it to users. Adapt the steps for your
organization's standards and the PowerBuilder license model you use.

## Prerequisites

- AWS account with AppStream 2.0 permissions
- VPC and subnets with outbound access to required endpoints
- PowerBuilder installer media and license (file or license server)
- Windows AppStream base image that matches PowerBuilder requirements
- Optional: Active Directory or SAML IdP for user access
- Optional: S3 bucket for installers and user home folders

## Terraform automation

Terraform configuration is available in `terraform/` to provision the VPC,
image builder, and AppStream stack. Review `terraform/README.md` for the apply
sequence and set `appstream_image_name` after building the PowerBuilder image.

## 1. Plan networking and access

1. Pick VPC subnets that can reach:
   - PowerBuilder license server (if used)
   - File shares or S3 for installers and user content
2. Create security groups that allow required outbound ports.
3. Decide whether the fleet will be domain-joined.

## 2. Create an Image Builder

1. In AppStream 2.0, choose Images, then Launch Image Builder.
2. Select a Windows base image supported by PowerBuilder.
3. Choose instance size based on install size and build time.
4. Attach the VPC, subnets, and security group from Step 1.
5. Assign an IAM role with access to required S3 buckets (if used).

## 3. Connect to the Image Builder

1. Use the AppStream console to connect to the Image Builder.
2. Run Windows Update and reboot if needed.

## 4. Install prerequisites

1. Install required runtimes for PowerBuilder (example: .NET, VC++ runtimes).
2. Install any database clients or SDKs needed by your PowerBuilder apps.

## 5. Install PowerBuilder

1. Copy or download the installer to the Image Builder.
2. Run the installer as Administrator.
3. Apply the license:
   - License file: place it in the required directory.
   - License server: verify connectivity and configuration.
4. Launch PowerBuilder once to complete first-run setup.

## 6. Register the application with Image Assistant

1. Open AppStream Image Assistant.
2. Add the PowerBuilder executable and set the working directory.
3. Configure icons and display names.
4. Save the application list and continue.

## 7. Optimize and create the image

1. Remove installers and temporary files from the Image Builder.
2. Run Image Assistant to create the image.
3. Name the image with a version tag (example: powerbuilder-2026-01).

## 8. Create a Fleet

1. Create a fleet using the new image.
2. Set instance type based on expected load.
3. Configure:
   - User home folders (S3) if persistent storage is required.
   - Domain join if users need access to network resources.
4. Choose On-Demand or Always-On based on usage patterns.

## 9. Create a Stack and publish

1. Create a stack and attach the fleet.
2. Configure user access (SAML, user pool, or Active Directory).
3. Set application settings (clipboard, file transfer, printing).
4. Share the stack URL with users and test access.

## 10. Validation checklist

- PowerBuilder launches in an AppStream session.
- License activates successfully.
- Network resources and databases are reachable.
- User profile persistence works as expected.

## 11. Troubleshooting tips

- App not visible: verify Image Assistant app list and image refresh.
- License failures: check security group outbound rules and DNS.
- Performance issues: increase instance type or enable Always-On.

## 12. Maintenance

1. Use Image Builder to apply updates and build a new image.
2. Update the fleet to the new image during a maintenance window.
3. Retire old images after validation.
