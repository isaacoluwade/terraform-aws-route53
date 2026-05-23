# `examples/complete` — DR zone + multi-region private zone attachment

Provisions:

- One public hosted zone in the primary region.
- One private hosted zone attached to **two** VPCs — one in the primary
  region and one in the DR region. This exercises the per-attachment
  `vpc_region` behavior; the module does not hardcode `var.region` on every
  attachment.
- One DR public hosted zone in the DR region, created via the `aws.dr`
  aliased provider. The DR region is whatever `aws.dr` is configured for —
  there is no separate `dr_region` variable on the module.

## Apply

```bash
terraform init
terraform apply \
  -var primary_vpc_id=vpc-aaaa1111 \
  -var dr_vpc_id=vpc-bbbb2222
```

## Tear down

```bash
terraform destroy \
  -var primary_vpc_id=vpc-aaaa1111 \
  -var dr_vpc_id=vpc-bbbb2222
```

> Note: removing a VPC from `vpc_ids` between applies will detach the
> private zone from that VPC. Pods in the detached VPC stop resolving the
> platform's internal names. Treat removals carefully.
