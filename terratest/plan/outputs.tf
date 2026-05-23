output "public_zone_id" {
  description = "ID of the public hosted zone."
  value       = module.route53.public_zone_id
}

output "private_zone_id" {
  description = "ID of the private hosted zone."
  value       = module.route53.private_zone_id
}

output "public_name_servers" {
  description = "Authoritative name servers for the public zone."
  value       = module.route53.public_name_servers
}

output "dr_zone_id" {
  description = "ID of the DR hosted zone (null when not configured)."
  value       = module.route53.dr_zone_id
}

output "region" {
  description = "Echo of the primary region."
  value       = module.route53.region
}
