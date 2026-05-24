# Changelog

All notable changes to this module are documented here. Format based on
[Keep a Changelog](https://keepachangelog.com/), versioning follows
[SemVer](https://semver.org/).

## [2.0.0] - 2026-05-24

### Breaking changes

- **Region short-code derivation rewritten** (S-1 fix). The `region_code`
  local previously derived its value from a substring formula that produced
  non-canonical codes (`us-east-1` → `useast1`, `eu-west-2` → `euwest2`,
  `ap-southeast-1` → `apsoutheast1`). v2.0.0 replaces it with an explicit
  `region_code_map` lookup, giving the canonical short codes
  (`use1`, `euw2`, `apse1`, ...). **Every resource name and every `Name`
  tag in this module shifts as a result.** Consumers upgrading from
  v1.x will see destroy+recreate on first apply.

  See [`UPGRADE_GUIDE.md`](../UPGRADE_GUIDE.md) at the workspace root for
  the recommended per-environment cutover sequence.
- **`var.dr_region` removed** (R-C1 fix). The variable never actually
  drove the DR zone's region — that was sourced from whatever the
  `aws.dr` aliased provider was configured for. The variable was a
  misleading consumer-facing signal. DR is now controlled exclusively
  by the `aws.dr` provider config; `var.dr_zone_name` triggers DR
  creation. See the "DR region semantics" section in the README.

  Migration: drop `dr_region = ...` from the module call. Make sure the
  `aws.dr` provider in the consumer's root config points at the desired
  region.

- **`var.vpc_ids` shape changed** (R-C2 fix). Was `list(string)` (each
  VPC implicitly attached in `var.region`). Now
  `list(object({ id = string, region = optional(string) }))` so each
  VPC carries its own region — fixes cross-region private-zone
  attachment. When `region` is omitted on an entry it falls back to
  `var.region`.

  Migration: change `vpc_ids = ["vpc-aaa", "vpc-bbb"]` to
  `vpc_ids = [{ id = "vpc-aaa" }, { id = "vpc-bbb" }]`. Per-entry
  `region` only needed for VPCs in other regions.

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
