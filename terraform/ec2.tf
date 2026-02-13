# --- IAM Role ---

data "aws_iam_policy_document" "ec2_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ec2" {
  name_prefix        = "${var.project_name}-ec2-"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json

  tags = { Name = "${var.project_name}-ec2-role" }
}

# SSM Session Manager access
resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# S3 access for file storage
data "aws_iam_policy_document" "s3_access" {
  statement {
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:ListBucket",
    ]

    resources = [
      aws_s3_bucket.files.arn,
      "${aws_s3_bucket.files.arn}/*",
    ]
  }
}

resource "aws_iam_role_policy" "s3_access" {
  name_prefix = "${var.project_name}-s3-"
  role        = aws_iam_role.ec2.id
  policy      = data.aws_iam_policy_document.s3_access.json
}

resource "aws_iam_instance_profile" "ec2" {
  name_prefix = "${var.project_name}-ec2-"
  role        = aws_iam_role.ec2.name
}

# --- EC2 Instance ---

resource "aws_instance" "mattermost" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.private[0].id
  vpc_security_group_ids = [aws_security_group.ec2.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2.name

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
    encrypted   = true
  }

  user_data = templatefile("${path.module}/templates/user_data.sh.tftpl", {
    docker_image = var.mattermost_docker_image
    db_host      = aws_db_instance.main.address
    db_port      = aws_db_instance.main.port
    db_name      = var.db_name
    db_username  = var.db_username
    db_password  = var.db_password
    s3_bucket    = aws_s3_bucket.files.id
    aws_region   = var.aws_region
    site_url     = var.domain_name != "" ? "https://${var.domain_name}" : "http://${aws_lb.main.dns_name}"
  })

  user_data_replace_on_change = true

  tags = { Name = "${var.project_name}-server" }

  depends_on = [
    aws_nat_gateway.main,
    aws_db_instance.main,
  ]
}
