resource "aws_ebs_encryption_by_default" "default_encryption" {
  enabled = true
}

# KMS key for encryption
resource "aws_kms_key" "ebs_encryption" {
  description             = "KMS key for EBS encryption"
  deletion_window_in_days = 10

  tags = {
    Name = "EBS-KMS-Key"
  }
}



#Module to create IAM role for the instance profile

module "IAM_role" {

    for_each = local.IAM_role

    source = "../common_modules/create_IAM_role"

    role_name = each.key

}



#Module to create instance profile to attach to EC2 instance

module "EC2_instance_profile" {
  
  for_each = toset(local.instance_profile)

  source = "../common_modules/create_instance_profile"

  profile_name = each.key

  role_name = module.IAM_role["EC2-NewRole"].role

}



#module to create EC2 instance and attach instance profile to EC2 instance


module "create_ec2_instance" {

  source = "../common_modules/create_ec2_instances"

  ami = local.ami_name

  instance_profile = module.EC2_instance_profile["New-EC2-Instance-Profile"].profile

  instance_name = local.ec2_instance_name

  instance_type = local.instance_type

  key_name = local.key_name

  security_group = local.security_group
  
  subnet_id = local.subnet_id
}





resource "aws_ebs_volume" "secure_volume" {
  availability_zone = module.create_ec2_instance.availability_zone
  size              = 50
  type              = "gp3"

  encrypted         = true
  kms_key_id        = aws_kms_key.ebs_encryption.arn

  tags = {
    Name        = "SecureEBSVolume"
    Environment = "Production"
  }
}




resource "aws_volume_attachment" "attach_existing" {
  device_name = "/dev/sdf"             # Device name on the instance
  volume_id   = aws_ebs_volume.secure_volume.id # Your existing EBS volume ID
  instance_id = module.create_ec2_instance.instance_id
  force_detach = true                   # Optional: forces detachment if already attached
}




#Defining the cross account policy
resource "aws_iam_policy" "cross_account_policy" {

  name = "Cross-account-policy-S3"

  description = "Cross account policy for EC2 instance role"

  policy = file("../common_modules/Policies/EC2_S3_crossaccount.policy")
  
}


#Attaching Cross account policy to IAM Role
resource "aws_iam_role_policy_attachment" "cross_account_policy_attachment" {

  role = module.IAM_role["EC2-NewRole"].role

  policy_arn = aws_iam_policy.cross_account_policy.arn
  
}

#Defining SSM policy
resource "aws_iam_policy" "SSM_policy" {

  name = "SSM-Custom_Policy"

  description = "SSM instance role"

  policy = file("../common_modules/Policies/SSM_policy.policy")
  
}

#Attaching SSM policy to IAM Role
resource "aws_iam_role_policy_attachment" "SSM_policy_attachment" {

  role = module.IAM_role["EC2-NewRole"].role

  policy_arn = aws_iam_policy.SSM_policy.arn
  
}
