output "public_zone_id" {
  description = "ID of the primary public hosted zone."
  value       = module.route53.public_zone_id
}

output "private_zone_id" {
  description = "ID of the private hosted zone (attached to both primary and DR VPCs)."
  value       = module.route53.private_zone_id
}

output "dr_zone_id" {
  description = "ID of the DR public hosted zone (created in the aws.dr provider's region)."
  value       = module.route53.dr_zone_id
}

output "delegation_snippet" {
  description = "Authoritative name servers for the primary public zone — copy into your registrar."
  value       = module.route53.public_name_servers
}
