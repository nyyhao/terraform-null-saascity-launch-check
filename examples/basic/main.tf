module "launch_check" {
  source = "../.."

  site_url      = "https://saascity.io"
  check_robots  = true
  check_sitemap = true
  check_og_meta = true
  fail_on_error = false
}

output "launch_score" {
  value = module.launch_check.score
}

output "launch_ready" {
  value = module.launch_check.ready
}

output "launch_checks" {
  value = module.launch_check.checks
}
