# Changelog

All notable changes to this module are documented here. Format based on
[Keep a Changelog](https://keepachangelog.com/), versioning follows
[SemVer](https://semver.org/).

## [1.0.0] - 2026-05-23

### Added

- Initial release of `terraform-aws-route53`.
- One public hosted zone for the platform's external domain.
- One private hosted zone attached to consumer-provided VPC(s) — each
  attachment carries its own region, supporting multi-region private zone
  attachment in a single module call.
- Optional DR public hosted zone in a second region, provisioned via the
  required `aws.dr` aliased provider.
- Native `terraform test` suite covering zone creation, VPC attachment,
  conditional DR resource, tag spine, naming convention, and validation
  negatives.
- Terratest verifying name server allocation and zone existence in AWS.
- `examples/main/` minimal consumer and `examples/complete/` full-featured
  consumer (DR zone + cross-region VPC attachment).

### Module contract

- Required inputs: `project`, `environment`, `region`, `public_zone_name`,
  `private_zone_name`, `vpc_ids` (list of `{ id, region? }`).
- Optional inputs: `dr_zone_name`, `tags`.
- Outputs: `public_zone_id`, `public_zone_name`, `private_zone_id`,
  `private_zone_name`, `public_name_servers`, `dr_zone_id`, `region`.

### Design decisions vs the prior draft

- `var.dr_region` is **not** declared. The DR region is the region of the
  `aws.dr` aliased provider. Declaring a separate variable was misleading in
  the prior draft because the variable did not actually drive the resource's
  region. See README "DR region semantics" for the full rationale.
- `var.vpc_ids` is a **list of objects** with optional `region`, not a flat
  `list(string)`. The prior draft hardcoded `vpc_region = var.region` on every
  attachment, silently breaking multi-region private zone attachment. See
  README "Multi-region private zone attachment".

[1.0.0]: https://github.com/example/terraform-aws-route53/releases/tag/v1.0.0
