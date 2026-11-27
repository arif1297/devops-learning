# AWS Assignment 2 — Application Load Balancer

## Overview

This project demonstrates the deployment of a highly available web application using an AWS Application Load Balancer (ALB).

Two EC2 instances were deployed across different Availability Zones within a custom VPC. The Application Load Balancer distributes incoming HTTP traffic between the instances, while security groups prevent users from directly accessing the web servers.

## Objectives

- Build a custom VPC with two public subnets across different Availability Zones.
- Deploy and configure two EC2 instances as web servers.
- Configure an Application Load Balancer to distribute incoming traffic.
- Implement security groups to restrict direct access to the EC2 instances.
- Configure a target group and health checks.
- Test and verify load balancing and security configurations.

## Architecture

The infrastructure consists of the following AWS resources:

| Resource | Quantity |
|---|---:|
| Custom VPC | 1 |
| Availability Zones | 2 |
| Public Subnets | 2 |
| Internet Gateway | 1 |
| Custom Route Table | 1 |
| EC2 Instances | 2 |
| Custom Security Groups | 2 |
| Target Group | 1 |
| Application Load Balancer | 1 |

### Infrastructure Diagram

<img width="1536" height="1024" alt="image" src="https://github.com/user-attachments/assets/1d55b90d-4185-4d05-ad9f-bd26c04ee9c5" />

Incoming traffic reaches the Application Load Balancer through the internet-facing configuration. The ALB then forwards requests to healthy EC2 instances registered within the target group.

## Implementation

### 1. VPC and Networking

Created a custom VPC with two public subnets located in separate Availability Zones.

| Resource | CIDR Block |
|---|---|
| VPC | 10.0.0.0/16 |
| Public Subnet 1 | 10.0.1.0/24 |
| Public Subnet 2 | 10.0.2.0/24 |

An Internet Gateway was created and attached to the VPC. A public route table was configured with a default route (`0.0.0.0/0`) pointing to the Internet Gateway and associated with both public subnets.

This provided internet connectivity while allowing resources to be distributed across multiple Availability Zones.

<img width="1148" height="314" alt="Screenshot From 2026-11-26 19-01-58" src="https://github.com/user-attachments/assets/2d59adf3-b64e-4064-9e62-92a450ee6325" />

### 2. Security Groups

Two separate security groups were created to control traffic between the internet, Application Load Balancer and EC2 instances.

#### ALB Security Group

| Direction | Protocol | Port | Source/Destination |
|---|---|---|---|
| Inbound | HTTP | 80 | 0.0.0.0/0 |
| Outbound | All traffic | All | 0.0.0.0/0 |

#### EC2 Security Group

| Direction | Protocol | Port | Source/Destination |
|---|---|---|---|
| Inbound | HTTP | 80 | ALB Security Group |
| Outbound | All traffic | All | 0.0.0.0/0 |

The EC2 security group references the ALB security group rather than allowing HTTP traffic from the public internet.

This ensures that incoming web traffic must pass through the Application Load Balancer before reaching either web server.



<img width="1157" height="436" alt="Screenshot From 2026-11-26 19-03-31" src="https://github.com/user-attachments/assets/982b3d85-1923-442a-9c68-a31d0a0b0733" />



<img width="1144" height="398" alt="Screenshot From 2026-11-26 19-07-57" src="https://github.com/user-attachments/assets/8c54ab07-39e0-4a60-bd69-538c02150d58" />



<img width="1144" height="398" alt="Screenshot From 2026-11-26 19-08-05" src="https://github.com/user-attachments/assets/a7e20e72-46e1-44b8-ae4d-878e4c0f7ba5" />



### 3. EC2 Instance Deployment

Two Amazon Linux EC2 instances were launched within the custom VPC, with each instance located in a different public subnet and Availability Zone.

EC2 user data was used to automate the installation and configuration of the web servers during instance launch.

Each web server was configured to return different webpage content:

- EC2 Instance 1 — Server 1
- EC2 Instance 2 — Server 2

The different responses made it possible to identify which instance was handling each incoming request during testing.

Both instances were assigned the same EC2 security group.

<img width="1139" height="86" alt="Screenshot From 2026-11-26 19-02-43" src="https://github.com/user-attachments/assets/f3c05a07-2f65-4c63-bcba-357d876138e6" />

### 4. Target Group Configuration

A target group was created to register both EC2 instances as destinations for incoming application traffic.

| Setting | Configuration |
|---|---|
| Target Type | Instances |
| Protocol | HTTP |
| Port | 80 |
| Health Check Protocol | HTTP |
| Health Check Path | / |
| Registered Targets | 2 |

Health checks allow the Application Load Balancer to monitor the availability of the web servers and normally distribute traffic only to healthy instances.

<img width="1149" height="543" alt="Screenshot From 2026-11-26 19-12-52" src="https://github.com/user-attachments/assets/ec08efb6-b2a0-451c-8052-4e09f6952da2" />

### 5. Application Load Balancer Configuration

An internet-facing Application Load Balancer was deployed across both public subnets.

The following configuration was applied:

| Setting | Configuration |
|---|---|
| Load Balancer Type | Application |
| Scheme | Internet-facing |
| IP Address Type | IPv4 |
| Availability Zones | 2 |
| Listener Protocol | HTTP |
| Listener Port | 80 |
| Default Action | Forward to target group |

The ALB was assigned its own security group and configured to forward incoming HTTP requests to the registered EC2 instances.

Deploying the ALB and EC2 instances across multiple Availability Zones improves application availability by reducing reliance on a single Availability Zone.



<img width="1148" height="557" alt="Screenshot From 2026-11-26 19-12-28" src="https://github.com/user-attachments/assets/a5414e74-0298-415c-803f-5a288af93991" />



<img width="1148" height="557" alt="Screenshot From 2026-11-26 19-12-31" src="https://github.com/user-attachments/assets/c48b5a1a-6d56-42a3-8b92-deb6d98856c9" />



## Testing and Verification

### Test 1 — Target Group Health Checks

Verified that both EC2 instances were registered within the target group and reporting a healthy status.

**Expected result:** Both instances are healthy and available to receive traffic.

<img width="1149" height="543" alt="Screenshot From 2026-11-26 19-12-52" src="https://github.com/user-attachments/assets/732d6294-3d84-43cf-8406-c63b44832d62" />

### Test 2 — ALB Accessibility and Traffic Distribution

Accessed the web application using the DNS name assigned to the Application Load Balancer.

Multiple HTTP requests were sent to the same ALB DNS name to verify that incoming traffic was distributed between both EC2 instances.

Each instance was configured to display different webpage content (Server 1 and Server 2), allowing the responding instance to be identified.

**Expected result:** The application is accessible through the ALB, with requests successfully distributed between both EC2 instances.

**Server 1 response**

<img width="868" height="137" alt="Screenshot From 2026-11-27 19-59-25" src="https://github.com/user-attachments/assets/fc7006f3-b91b-472d-ae5c-0d570ea00919" />

**Server 2 response**

<img width="868" height="137" alt="image" src="https://github.com/user-attachments/assets/5675384e-4ada-4193-a176-82bfaef6bbc5" />

### Test 3 — Direct EC2 Access Restriction

Attempted to access both EC2 web servers directly using their public IPv4 addresses.

The EC2 security group was configured to accept HTTP traffic exclusively from the ALB security group.

**Expected result:** Direct HTTP requests to either EC2 instance fail, while requests through the ALB remain successful.

<img width="482" height="111" alt="Screenshot From 2026-11-26 19-01-14" src="https://github.com/user-attachments/assets/743a4dac-a2a1-4075-80bc-87cfa2932bb0" />

## Security and Architectural Considerations

This project uses two public subnets without a NAT Gateway. Public IPv4 addresses allow the EC2 instances to access the internet for package installation, while security groups restrict unsolicited inbound traffic.

In a production environment, a more isolated architecture would typically place the Application Load Balancer in public subnets and the EC2 instances in private subnets.

Additional production improvements could include:

- HTTPS listeners and SSL/TLS certificates.
- Auto Scaling Groups for automatic scaling and instance replacement.
- Private subnets for backend instances.
- CloudWatch monitoring and alerting.
- Infrastructure provisioning using Terraform.

## Skills Developed

- AWS VPC and networking configuration.
- Multi-Availability Zone infrastructure deployment.
- EC2 provisioning and user data automation.
- Application Load Balancer configuration.
- Target group registration and health checks.
- Security group referencing and traffic restriction.
- Infrastructure testing and verification.
- High availability and load balancing concepts.

## Key Takeaways

This assignment developed my understanding of how Application Load Balancers distribute incoming traffic across multiple backend servers.

It also demonstrated how security groups can be used together to control communication between infrastructure components, rather than exposing individual servers directly to the internet.

Building on my previous VPC and Networking assignment, this project allowed me to apply networking, security and high availability concepts within a practical AWS environment.

## Conclusion

This project demonstrates a multi-Availability Zone web application architecture using an Application Load Balancer, two EC2 instances and controlled network access.

The assignment provided practical experience in designing, deploying, securing and testing AWS infrastructure, while establishing a foundation for more advanced cloud architectures and infrastructure automation.
