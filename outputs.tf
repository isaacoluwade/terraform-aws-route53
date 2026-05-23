output "public_zone_id" {
  description = "ID of the public hosted zone. Pass to cert-manager / ExternalDNS configs."
  value       = aws_route53_zone.public.zone_id
}

output "public_zone_name" {
  description = "Name of the public hosted zone (echo of input)."
  value       = aws_route53_zone.public.name
}

output "private_zone_id" {
  description = "ID of the private hosted zone."
  value       = aws_route53_zone.private.zone_id
}

output "private_zone_name" {
  description = "Name of the private hosted zone (echo of input)."
  value       = aws_route53_zone.private.name
}

output "public_name_servers" {
  description = "Authoritative NS records for the public zone. Add these as NS records at your domain registrar to delegate the zone to AWS."
  value       = aws_route53_zone.public.name_servers
}

output "dr_zone_id" {
  description = "ID of the DR hosted zone when configured. Null otherwise."
  value       = var.dr_zone_name != null ? aws_route53_zone.dr[0].zone_id : null
}

output "region" {
  description = "Echo of the input region. Convenient when wiring multiple modules in a composition."
  value       = var.region
}
