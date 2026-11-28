output "site_url" {
  description = "Normalized base URL that was audited."
  value       = local.base_url
}

output "ready" {
  description = "True when all enabled launch-readiness checks passed."
  value       = local.ready
}

output "score" {
  description = "Overall launch-readiness score from 0 to 100."
  value       = local.score
}

output "homepage_status_code" {
  description = "HTTP status code returned by the homepage."
  value       = local.homepage_status
}

output "robots_status_code" {
  description = "HTTP status code returned by /robots.txt (null if disabled)."
  value       = local.robots_status
}

output "sitemap_status_code" {
  description = "HTTP status code returned by /sitemap.xml (null if disabled)."
  value       = local.sitemap_status
}

output "checks" {
  description = "Map of individual boolean launch-readiness check results."
  value       = local.checks
}
