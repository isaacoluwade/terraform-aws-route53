# `examples/main` — minimal Route 53 zones

Provisions one public hosted zone and one private hosted zone attached to a
single VPC. No DR zone.

## Apply

```bash
terraform init
terraform apply -var vpc_id=vpc-12345678
```

The `delegation_snippet` output is the list of authoritative name servers
for the public zone — paste these into your domain registrar's NS records to
delegate the zone to AWS.

## Tear down

```bash
terraform destroy -var vpc_id=vpc-12345678
```
