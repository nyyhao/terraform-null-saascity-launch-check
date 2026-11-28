# terraform-null-saascity-launch-check

An [OpenTofu](https://opentofu.org) and [Terraform](https://www.terraform.io) module that verifies SaaS landing page launch readiness directly inside your infrastructure pipeline — checking HTTPS, HTTP status, `<title>`, meta description, Open Graph tags (`og:title`, `og:description`, `og:image`), `/robots.txt` staging-block regressions, and `/sitemap.xml` validity.

Built and maintained by [SaaSCity](https://saascity.io).

## Usage

```hcl
module "launch_check" {
  source = "git::https://github.com/nyyhao/terraform-null-saascity-launch-check.git?ref=v1.0.0"

  site_url      = "https://yourproduct.com"
  check_robots  = true
  check_sitemap = true
  check_og_meta = true
  fail_on_error = true
}

output "launch_readiness_score" {
  value = module.launch_check.score
}

output "launch_readiness_checks" {
  value = module.launch_check.checks
}
```

## Requirements

| Name | Version |
| :--- | :--- |
| terraform / opentofu | `>= 1.5.0` |
| hashicorp/http | `>= 3.4.0` |
| hashicorp/null | `>= 3.2.0` |

## Inputs

| Name | Description | Type | Default | Required |
| :--- | :--- | :--- | :--- | :---: |
| `site_url` | Base HTTPS URL of the SaaS landing page to validate. | `string` | — | yes |
| `check_robots` | Fetch and inspect `/robots.txt` for HTTP 200 and accidental `Disallow: /`. | `bool` | `true` | no |
| `check_sitemap` | Fetch and inspect `/sitemap.xml` for HTTP 200 and valid `<urlset>`/`<sitemapindex>`. | `bool` | `true` | no |
| `check_og_meta` | Inspect homepage HTML for `og:title`, `og:description`, and `og:image`. | `bool` | `true` | no |
| `request_timeout_ms` | HTTP request timeout in milliseconds (`1000`–`60000`). | `number` | `10000` | no |
| `fail_on_error` | Fail the `null_resource.launch_gate` precondition when any enabled check fails. | `bool` | `false` | no |
| `user_agent` | Custom `User-Agent` header sent by HTTP probes. | `string` | `SaaSCity-Launch-Check-Terraform/1.0 (+https://saascity.io)` | no |

## Outputs

| Name | Description |
| :--- | :--- |
| `site_url` | Normalized base URL that was audited. |
| `ready` | `true` when all enabled launch-readiness checks passed. |
| `score` | Overall launch-readiness score (`0`–`100`). |
| `homepage_status_code` | HTTP status code returned by the homepage. |
| `robots_status_code` | HTTP status code returned by `/robots.txt` (`null` if disabled). |
| `sitemap_status_code` | HTTP status code returned by `/sitemap.xml` (`null` if disabled). |
| `checks` | Map of individual boolean launch-readiness check results. |

## Related Free Tools

- [SaaSCity Launch Directory](https://saascity.io) — Launch your SaaS and discover verified developer & startup tools.
- [Free `robots.txt` Generator](https://saascity.io/free-tools/robots-txt-generator) — Generate search & AI-crawler `robots.txt` rules.
- [Free Domain Rating Checker](https://saascity.io/free-tools/domain-rating-checker) — Check authority and backlink readiness before launch.
- [SaaSCity MCP Server](https://saascity.io/mcp) — Connect AI coding agents directly to launch-readiness checks.

## License

MIT © [SaaSCity](https://saascity.io)
