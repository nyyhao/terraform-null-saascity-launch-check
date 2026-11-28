variable "site_url" {
  description = "Base HTTPS URL of the SaaS landing page to validate (e.g. https://saascity.io)."
  type        = string

  validation {
    condition     = can(regex("^https?://[^/]+", var.site_url))
    error_message = "site_url must start with http:// or https://."
  }
}

variable "check_robots" {
  description = "Whether to fetch and inspect /robots.txt for status 200 and accidental staging Disallow: / blocks."
  type        = bool
  default     = true
}

variable "check_sitemap" {
  description = "Whether to fetch and inspect /sitemap.xml for status 200 and valid XML sitemap root."
  type        = bool
  default     = true
}

variable "check_og_meta" {
  description = "Whether to inspect homepage HTML for Open Graph tags (og:title, og:description, og:image)."
  type        = bool
  default     = true
}

variable "request_timeout_ms" {
  description = "HTTP request timeout in milliseconds."
  type        = number
  default     = 10000

  validation {
    condition     = var.request_timeout_ms >= 1000 && var.request_timeout_ms <= 60000
    error_message = "request_timeout_ms must be between 1000 and 60000."
  }
}

variable "fail_on_error" {
  description = "When true, fails the plan/apply precondition if any enabled launch-readiness check fails."
  type        = bool
  default     = false
}

variable "user_agent" {
  description = "User-Agent header sent during launch-readiness HTTP probes."
  type        = string
  default     = "SaaSCity-Launch-Check-Terraform/1.0 (+https://saascity.io)"
}
