data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

resource "aws_iam_role" "app" {
  name = "tf-waf-lab-app-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.app.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "app" {
  name = "tf-waf-lab-app-profile"
  role = aws_iam_role.app.name
}

resource "aws_instance" "app" {
  ami                    = data.aws_ami.al2023.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public[0].id
  vpc_security_group_ids = [aws_security_group.app.id]
  iam_instance_profile   = aws_iam_instance_profile.app.name

  user_data_replace_on_change = true
  user_data                   = <<-EOF
    #!/bin/bash
    dnf install -y python3-pip
    pip3 install flask
    mkdir -p /opt/app
    cat > /opt/app/app.py <<'PY'
    from flask import Flask
    app = Flask(__name__)

    @app.route("/health")
    def health():
        return "ok"

    @app.route("/")
    def home():
        return "Hello from Terraform lab"

    app.run(host="0.0.0.0", port=5000)
    PY
    nohup python3 /opt/app/app.py > /var/log/app.log 2>&1 &
  EOF

  tags = { Name = "tf-waf-lab-flask" }
}
