# waf-lab-terraform

Personal lab (not production): CloudFront + AWS WAF in front of an ALB and an EC2 Flask app, with static files in a private S3 bucket. Built with Terraform and deployed by GitHub Actions through OIDC.

```
Viewer -> CloudFront (+ AWS WAF, scope CLOUDFRONT, us-east-1)
            |- /static/* -> S3 (private, Origin Access Control)
            '- default   -> ALB (2 AZs) -> EC2 Flask (:5000, SG allows only the ALB SG)
```

## Pipeline

| Event | Job | AWS role | What happens |
| --- | --- | --- | --- |
| Pull request to `main` | `plan` | `gha-waf-lab-plan` (read-only + state lock) | fmt, init, validate, plan; plan posted as a PR comment |
| Push / merge to `main` | `apply` | `gha-waf-lab-apply` (only this lab's services) | plan, then apply exactly that saved plan |
| Manual run | `apply` or `destroy` | `gha-waf-lab-apply` | for cleanup: run with `destroy` |

- No AWS keys in GitHub. Each job gets a short-lived token through OIDC.
- The plan role trusts only pull requests of this repo. The apply role trusts only jobs in the `lab-apply` environment of this repo.
- State: S3 bucket `tfstate-760460643507-lab`, key `waf-lab/terraform.tfstate`, locked with `use_lockfile`.

## Cost

About 0.05 USD per hour while it runs (ALB, t3.micro, public IPv4, WAF). Run the workflow with `destroy` on the same day.
