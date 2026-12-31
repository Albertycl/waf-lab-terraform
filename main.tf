terraform {                                    # settings for Terraform itself
  backend "s3" {                               # keep the state in S3
    bucket       = "tfstate-760460643507-lab"  # your existing bucket
    key          = "waf-lab/terraform.tfstate" # the file inside it
    region       = "us-east-1"                 # where the bucket is
    use_lockfile = true                        # one run at a time
  }
}

resource "random_pet" "my_first" { # "my_first" is your nickname
  length = 2                       # two words
}
