output "public_ip" {
  description = "public ip of instance"
  value       = aws_instance.ec2.public_ip
}

output "instance_id" {
  description = "instance id of instance"
  value       = aws_instance.ec2.id
}