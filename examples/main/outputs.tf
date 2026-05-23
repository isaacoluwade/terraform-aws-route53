output "public_zone_id" {
  description = "ID of the public hosted zone created by the module."
  value       = module.route53.public_zone_id
}

output "private_zone_id" {
  description = "ID of the private hosted zone created by the module."
  value       = module.route53.private_zone_id
}

output "delegation_snippet" {
  description = "Copy these NS values into your registrar to delegate the zone."
  value       = module.route53.public_name_servers
}
