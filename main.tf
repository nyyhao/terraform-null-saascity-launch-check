locals {
  base_url = trimsuffix(var.site_url, "/")
  is_https = startswith(lower(local.base_url), "https://")
}

data "http" "homepage" {
  url                = local.base_url
  request_timeout_ms = var.request_timeout_ms
  request_headers = {
    Accept     = "text/html,application/xhtml+xml"
    User-Agent = var.user_agent
  }
}

data "http" "robots" {
  count              = var.check_robots ? 1 : 0
  url                = "${local.base_url}/robots.txt"
  request_timeout_ms = var.request_timeout_ms
  request_headers = {
    Accept     = "text/plain"
    User-Agent = var.user_agent
  }
}

data "http" "sitemap" {
  count              = var.check_sitemap ? 1 : 0
  url                = "${local.base_url}/sitemap.xml"
  request_timeout_ms = var.request_timeout_ms
  request_headers = {
    Accept     = "application/xml,text/xml"
    User-Agent = var.user_agent
  }
}

locals {
  homepage_status = data.http.homepage.status_code
  homepage_ok     = local.homepage_status >= 200 && local.homepage_status < 400
  homepage_body   = data.http.homepage.response_body

  has_title            = can(regex("(?i)<title[^>]*>[^<]+</title>", local.homepage_body))
  has_meta_description = can(regex("(?i)<meta[^>]+name=[\"']description[\"']", local.homepage_body))
  has_og_title         = can(regex("(?i)<meta[^>]+property=[\"']og:title[\"']", local.homepage_body))
  has_og_description   = can(regex("(?i)<meta[^>]+property=[\"']og:description[\"']", local.homepage_body))
  has_og_image         = can(regex("(?i)<meta[^>]+property=[\"']og:image[\"']", local.homepage_body))
  og_meta_ok           = !var.check_og_meta || (local.has_og_title && local.has_og_description && local.has_og_image)

  robots_status = var.check_robots ? data.http.robots[0].status_code : null
  robots_body   = var.check_robots ? data.http.robots[0].response_body : ""
  robots_blocks_all = var.check_robots ? can(
    regex("(?im)^user-agent:\\s*\\*\\s*$[\\s\\S]*?^disallow:\\s*/\\s*$", local.robots_body)
  ) : false
  robots_ok = !var.check_robots || (local.robots_status == 200 && !local.robots_blocks_all)

  sitemap_status = var.check_sitemap ? data.http.sitemap[0].status_code : null
  sitemap_body   = var.check_sitemap ? data.http.sitemap[0].response_body : ""
  sitemap_ok = !var.check_sitemap || (
    local.sitemap_status == 200 &&
    (can(regex("(?i)<urlset[\\s>]", local.sitemap_body)) || can(regex("(?i)<sitemapindex[\\s>]", local.sitemap_body)))
  )

  checks = {
    https                = local.is_https
    homepage_http_ok     = local.homepage_ok
    title_tag            = local.has_title
    meta_description     = local.has_meta_description
    og_title             = local.has_og_title
    og_description       = local.has_og_description
    og_image             = local.has_og_image
    robots_txt_ok        = local.robots_ok
    robots_no_block_all  = !local.robots_blocks_all
    sitemap_xml_ok       = local.sitemap_ok
  }

  passed_count = length([for k, v in local.checks : k if v])
  total_checks = length(local.checks)
  score        = floor((local.passed_count * 100) / local.total_checks)
  ready        = local.is_https && local.homepage_ok && local.og_meta_ok && local.robots_ok && local.sitemap_ok
}

resource "null_resource" "launch_gate" {
  triggers = {
    site_url        = local.base_url
    homepage_status = tostring(local.homepage_status)
    robots_status   = tostring(coalesce(local.robots_status, 0))
    sitemap_status  = tostring(coalesce(local.sitemap_status, 0))
    score           = tostring(local.score)
    ready           = tostring(local.ready)
  }

  lifecycle {
    precondition {
      condition     = !var.fail_on_error || local.ready
      error_message = "Launch readiness check failed for ${local.base_url} (score=${local.score}/100, https=${local.is_https}, http=${local.homepage_status}, og=${local.og_meta_ok}, robots=${local.robots_ok}, sitemap=${local.sitemap_ok})."
    }
  }
}
