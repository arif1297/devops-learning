# Deploying WordPress on AWS

## Project Overview

The objective of this project was to deploy a publicly accessible WordPress website on AWS using Terraform.

Rather than manually provisioning infrastructure through the AWS Management Console, I used Infrastructure as Code (IaC) to create and manage AWS resources, alongside a Bash user-data script to automate the installation and configuration of WordPress.

---

## Objectives

- Provision AWS infrastructure using Terraform.
- Create a custom VPC and public subnet.
- Configure internet connectivity and security groups.
- Deploy an EC2 instance running Amazon Linux 2023.
- Automate the installation of WordPress and its dependencies.
- Make the WordPress website publicly accessible.
- Use Terraform input variables and outputs.
- Troubleshoot infrastructure and application deployment issues.

---

## Technologies Used

| Technology | Purpose |
|---|---|
| Terraform | Infrastructure as Code |
| AWS CLI | AWS authentication |
| Amazon EC2 | Application hosting |
| Amazon VPC | Network infrastructure |
| Amazon Linux 2023 | Server operating system |
| NGINX | Web server |
| PHP-FPM | Processing PHP code |
| MariaDB | Database management |
| WordPress | Content management system |
| Bash | Automated server configuration |
| Cloud-init | Executing the startup script |

---

## Infrastructure Architecture

<img width="821" height="724" alt="image" src="https://github.com/user-attachments/assets/6cc3bb44-92ac-4c70-b1fb-b5cc94fe9a0c" />


The infrastructure was deployed in the AWS London region (`eu-west-2`).

All application components were hosted on a single EC2 instance for this learning environment.

---

## 1. AWS Infrastructure Provisioning

### AWS Provider

I configured the Terraform AWS provider to communicate with AWS using my authenticated AWS CLI profile.

The deployment region was configured using a Terraform input variable.

### Virtual Private Cloud (VPC)

I created a custom VPC to provide an isolated network for the infrastructure.

| Configuration | Value |
|---|---|
| CIDR block | 10.0.0.0/16 |
| Instance tenancy | Default |
| Region | eu-west-2 |

### Public Subnet

I created a subnet within the VPC to host the EC2 instance.

| Configuration | Value |
|---|---|
| CIDR block | 10.0.1.0/24 |
| Subnet type | Public |

Terraform resource references were used to associate the subnet with the VPC.

### Internet Gateway and Route Table

An Internet Gateway was created and attached to the VPC to enable internet connectivity.

A route table was configured with the following route:

| Destination | Target |
|---|---|
| 0.0.0.0/0 | Internet Gateway |

The route table was then associated with the subnet.

This provided the subnet with a route to the public internet.

### Security Group

A security group was created to control incoming and outgoing network traffic.

| Direction | Protocol | Port | Source/Destination |
|---|---|---|---|
| Inbound | TCP | 80 | 0.0.0.0/0 |
| Outbound | All | All | 0.0.0.0/0 |

Inbound HTTP traffic allows users to access the WordPress website.

Outbound traffic allows the instance to download software packages and application dependencies.

The database was not directly exposed to the public internet.

### EC2 Instance

I provisioned an EC2 instance with the following configuration:

| Configuration | Value |
|---|---|
| Instance type | t3.micro |
| Operating system | Amazon Linux 2023 |
| Region | eu-west-2 |
| Network | Custom VPC |
| Subnet | Public subnet |
| Public IPv4 address | Enabled |
| Application | WordPress |

The EC2 instance was associated with the subnet and security group using Terraform resource references.

This allowed Terraform to automatically determine the dependencies between infrastructure resources.

---

## 2. Automated WordPress Installation

I developed a Bash user-data script to automatically install and configure WordPress during the EC2 instance's initial startup.

The script was referenced within the EC2 resource:

```hcl
user_data                   = file("user-data.sh")
user_data_replace_on_change = true
```

### NGINX

NGINX was installed and configured to serve the WordPress website.

The service was started and enabled to ensure it would automatically start after a system reboot.

### PHP

PHP and PHP-FPM were installed to execute the PHP code used by WordPress.

The MySQL extension was also installed to enable communication between WordPress and MariaDB.

### MariaDB

MariaDB was installed and configured as the database server.

The script automatically:

- Created a dedicated WordPress database.
- Created a database user.
- Restricted the user's privileges to the WordPress database.
- Started and enabled the MariaDB service.

### WordPress

The Bash script downloaded WordPress from its official website, extracted the installation files and moved them into the NGINX web directory.

```text
/usr/share/nginx/html/
```

The WordPress configuration file (`wp-config.php`) was created and updated with the required database connection details.

File ownership and permissions were also configured.

### NGINX Configuration

NGINX was configured to process WordPress requests and forward PHP requests to PHP-FPM.

The configuration was validated before restarting NGINX.

This automated the server-side installation process without requiring manual configuration through SSH.

---

## 3. Terraform Variables and Outputs

### Input Variables

I created a `variables.tf` file to make the Terraform configuration more flexible and reusable.

| Variable | Default Value |
|---|---|
| aws_region | eu-west-2 |
| instance_type | t3.micro |
| instance_name | wp-server |

These variables were referenced within the main Terraform configuration rather than hardcoding their values.

### Outputs

I created an outputs file to display important instance information following deployment.

The outputs included:

- EC2 instance ID.
- Public IPv4 address.

This allowed me to access the deployed website without manually retrieving the IP address from the AWS console.

---

## 4. Project File Structure

| File | Purpose |
|---|---|
| main.tf | AWS provider and infrastructure resources |
| variables.tf | Terraform input variables |
| outputs.tf | Instance output information |
| user-data.sh | Automated WordPress installation |
| README.md | Project documentation |

---

## 5. Terraform Deployment

The following Terraform commands were used throughout the project.

### Initialise Terraform

```bash
terraform init
```

Initialises the working directory and installs the required provider.

### Validate Configuration

```bash
terraform validate
```

Checks the Terraform configuration for syntax and internal configuration errors.

### Preview Infrastructure Changes

```bash
terraform plan
```

Displays the proposed infrastructure changes before deployment.

### Deploy Infrastructure

```bash
terraform apply
```

Provisions the AWS infrastructure according to the Terraform configuration.

Once the EC2 instance launches, cloud-init executes the Bash user-data script to install and configure WordPress.

---

## 6. Testing and Verification

### EC2 Instance

I verified through the AWS Management Console that the EC2 instance had been successfully provisioned and was running.

<img width="2324" height="1248" alt="Screenshot From 2026-12-22 14-21-37" src="https://github.com/user-attachments/assets/8c76574c-96fb-419d-9351-8f1a41e5480c" />


### WordPress Website

I accessed the WordPress website through the EC2 instance's public IPv4 address.

```text
http://PUBLIC_IP
```

The WordPress homepage loaded successfully, confirming that the application and public endpoint were working.

<img width="2559" height="1388" alt="Screenshot From 2026-12-22 14-21-23" src="https://github.com/user-attachments/assets/a7bfc3ef-309a-4d37-964b-098e0ed31d3a" />


### WordPress Administration Dashboard

I completed the initial WordPress setup and successfully accessed the administration dashboard.

This confirmed that NGINX, PHP and MariaDB were functioning together correctly.

<img width="2559" height="1388" alt="Screenshot From 2026-12-22 14-21-01" src="https://github.com/user-attachments/assets/31ca3ac7-505a-49e5-8a0c-dc43549f3c53" />


---

## 7. Project Outcome

All functional project objectives were successfully achieved.

- [x] AWS infrastructure provisioned using Terraform.
- [x] Custom VPC and public subnet configured.
- [x] Internet Gateway and routing configured.
- [x] Security group configured.
- [x] EC2 instance successfully deployed.
- [x] Automated server configuration using user data.
- [x] WordPress successfully installed.
- [x] Public endpoint accessible.
- [x] Terraform variables and outputs implemented.

---

## 8. Skills and Knowledge Developed

Throughout this project, I gained practical experience in:

- Infrastructure as Code (IaC).
- Terraform resource provisioning.
- Terraform state and resource dependencies.
- Terraform input variables and outputs.
- AWS networking and security.
- EC2 instance management.
- Linux package management.
- Bash scripting and automation.
- Web server and database integration.
- Cloud-init and system log analysis.
- Structured troubleshooting and root cause identification.
- Replacing individual Terraform resources.

---

## 9. Future Improvements

Although the deployment was successful, this project was designed as a learning environment rather than a production-ready solution.

Potential improvements include:

- Implementing HTTPS encryption.
- Using AWS Secrets Manager to manage database credentials.
- Using Amazon RDS to separate the database from the web server.
- Dynamically retrieving the correct AMI for the selected AWS region.
- Using Terraform modules to improve code reusability.
- Implementing monitoring and automated backups.
- Introducing load balancing and high availability.

Database credentials have been replaced with placeholders in the public repository. Terraform state files and other sensitive files should not be committed to version control.

---

## 10. Resource Cleanup

The infrastructure can be removed using Terraform to prevent unnecessary AWS charges.

```bash
terraform plan -destroy
```

```bash
terraform destroy
```

The destruction plan should be reviewed before proceeding. Any required application data should be backed up before destroying the infrastructure.

---

## 11. Troubleshooting

During the project, I encountered two significant deployment issues that required investigation and resolution.

### Issue 1 – AWS Region and AMI Configuration

**Problem**

During the deployment process, Terraform was unable to successfully provision the EC2 instance.

After changing the deployment region from Stockholm (`eu-north-1`) to London (`eu-west-2`), I encountered the following error:

```text
InvalidAMIID.NotFound:
The specified image ID does not exist.
```

**Investigation**

I reviewed the Terraform AWS provider configuration and the AMI selected for the EC2 instance.

I identified that the AMI ID had been obtained from the Stockholm region, while Terraform was configured to deploy infrastructure in London.

AMI IDs are region-specific, meaning that the same operating system can have different AMI IDs in different AWS regions.

**Resolution**

- Standardised the deployment region to London (`eu-west-2`).
- Located an appropriate Amazon Linux 2023 AMI in London.
- Updated the AMI ID within the Terraform configuration.
- Reviewed the deployment plan and reapplied the configuration.

**Result**

The EC2 instance was successfully provisioned and Terraform returned the instance ID and public IP address.

**Key Learning**

AWS resources are region-specific. Changing the deployment region requires reviewing regional dependencies, particularly hardcoded resource identifiers such as AMI IDs.

---

### Issue 2 – User-Data Script Failure

**Problem**

Although the EC2 instance was successfully deployed and publicly accessible, the browser displayed the default NGINX welcome page instead of WordPress.

This indicated that the networking and web server were functioning, but the application installation had not completed successfully.

**Investigation**

I accessed the EC2 system logs through the AWS Management Console to investigate the cloud-init execution.

The logs confirmed that NGINX and PHP had been installed successfully, but the MariaDB installation had failed.

The following errors were identified:

```text
No match for argument: mariadb
Error: Unable to find a match: mariadb
Failed to run module scripts-user
```

The original installation command was:

```bash
dnf install mariadb mariadb105-server -y
```

The unversioned MariaDB package name was not recognised by the Amazon Linux 2023 package repository.

Because the Bash script contained `set -e`, execution stopped when the installation command failed. Consequently, the remaining WordPress installation commands were never executed.

**Resolution**

I corrected the package name to use the appropriate version-specific MariaDB packages:

```bash
dnf install mariadb105 mariadb105-server -y
```

Rather than destroying and rebuilding the entire infrastructure, I used Terraform's resource replacement functionality to recreate only the affected EC2 instance.

```bash
terraform plan -replace=aws_instance.ec2
```

The plan showed:

```text
Plan: 1 to add, 0 to change, 1 to destroy.
```

After reviewing the plan, I applied the replacement:

```bash
terraform apply -replace=aws_instance.ec2
```

The replacement instance executed the corrected user-data script while preserving the surrounding networking infrastructure.

**Result**

WordPress was successfully installed, and both the public website and administration dashboard became accessible.

**Key Learning**

Successfully provisioning infrastructure does not necessarily mean the application has been successfully deployed.

This issue reinforced the importance of:

- Analysing system logs.
- Identifying the root cause before making changes.
- Understanding operating system package requirements.
- Performing controlled infrastructure changes.
- Verifying both infrastructure and application functionality.
