# Terraform Assignment 2 – EC2 Deployment with Cloud-Init

## Project Overview

This project demonstrates how Terraform and cloud-init can be used together to automate infrastructure provisioning and server configuration on AWS.

Building on my previous Terraform assignment, I deployed an EC2 instance running NGINX with a custom webpage, without manually configuring the server.

## Objectives

- Provision AWS infrastructure using Terraform.
- Write a cloud-init configuration using YAML.
- Automatically install and configure NGINX.
- Pass the cloud-init file to EC2 using Terraform user data.
- Deploy a publicly accessible custom webpage.
- Eliminate manual server configuration.

## Technologies Used

- Terraform
- AWS
- Amazon EC2
- Amazon Linux
- Cloud-init
- YAML
- NGINX
- HTML

## Infrastructure Architecture

<img width="1755" height="897" alt="image" src="https://github.com/user-attachments/assets/fac8ae94-7f4a-4807-adc7-76d00db90b15" />


## AWS Infrastructure

| Resource | Purpose |
|---|---|
| VPC | Provides an isolated network |
| Public Subnet | Hosts the EC2 instance |
| Internet Gateway | Enables internet connectivity |
| Route Table | Routes internet-bound traffic |
| Route Table Association | Associates the subnet with the route table |
| Security Group | Controls inbound and outbound traffic |
| EC2 Instance | Hosts the NGINX web server |
| Public IP | Allows users to access the website |

## Project Structure

```text
Assignment-2/
├── main.tf
├── variables.tf
├── outputs.tf
├── cloud-init.yaml
└── README.md
```

## Cloud-Init Configuration

Cloud-init is a tool that automatically configures cloud instances during their initial boot.

Unlike my previous assignment, where I used a Bash script for user data, this assignment uses a structured YAML configuration.

The cloud-init file performs the following tasks:

1. Updates package information.
2. Installs NGINX.
3. Enables and starts the NGINX service.
4. Creates a custom HTML webpage.

### Package Installation

```yaml
#cloud-config

package_update: true

packages:
  - nginx
```

Cloud-init automatically uses the operating system's package manager to install NGINX.

### Service Configuration

```yaml
runcmd:
  - systemctl enable --now nginx
```

The `--now` option starts NGINX immediately while also enabling it to start automatically after future reboots.

### Custom Webpage

A custom HTML webpage was created to explain:

- What Terraform provisioned.
- How cloud-init configured the EC2 instance.

This replaced the default NGINX welcome page and demonstrated that cloud-init successfully executed the configuration.

## Integrating Cloud-Init with Terraform

The cloud-init file was passed to the EC2 instance using the following Terraform argument:

```hcl
user_data = file("cloud-init.yaml")
```

The `file()` function reads the contents of the YAML file, while `user_data` passes those contents to the EC2 instance.

Cloud-init then processes the configuration during the instance's initial boot.

## Deployment Workflow

### 1. Initialise Terraform

```bash
terraform init
```

### 2. Validate the Configuration

```bash
terraform validate
```

### 3. Review the Execution Plan

```bash
terraform plan
```

The execution plan showed:

```text
Plan: 9 to add, 0 to change, 0 to destroy.
```

### 4. Deploy the Infrastructure

```bash
terraform apply
```

### 5. Verify the Deployment

After deployment, I accessed the EC2 instance's public IP address through my browser.

The custom NGINX webpage loaded successfully without requiring manual server configuration.

## Deployment Results

### Successful Terraform Deployment

<img width="845" height="457" alt="image" src="https://github.com/user-attachments/assets/6b1dcd3d-de56-4520-a35d-281319334d70" />


### Custom NGINX Webpage

<img width="1035" height="411" alt="Screenshot From 2026-12-23 14-02-41" src="https://github.com/user-attachments/assets/59f0fe77-bfcb-426b-a378-aada2c874c4f" />


## Terraform vs Cloud-Init

| Terraform | Cloud-init |
|---|---|
| Provisions infrastructure | Configures the operating system |
| Creates AWS resources | Installs software |
| Configures networking | Starts and enables services |
| Manages infrastructure state | Creates configuration files |

Together, these tools automate both infrastructure provisioning and initial server configuration.

## Key Learnings

Through this assignment, I developed a better understanding of:

- Cloud-init and automated instance configuration.
- YAML syntax and indentation.
- Terraform user data and the file() function.
- Reusing existing infrastructure configurations.
- Terraform state and separate project directories.
- Automating software installation and service configuration.
- Combining infrastructure provisioning with server configuration.

## Resource Cleanup

To avoid unnecessary AWS charges, the infrastructure can be removed using:

```bash
terraform destroy
```

## Conclusion

This assignment demonstrated how Terraform and cloud-init can work together to deploy a fully configured web server.

By separating infrastructure provisioning from server configuration, I was able to automate the deployment process and make the configuration more organised, reusable and maintainable.
