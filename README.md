# terraform-aws-route53

Provision the platform's Route 53 hosted zones: one public zone, one private
zone attached to consumer-provided VPC(s), and an optional DR public zone in
a second region.

This is module 8 of 10 in the [AWS MTKP Terraform Module Library](../projects/1-aws-mtkp-terraform-module-library/).

## Usage

```hcl
module "route53" {
  source = "git::https://github.com/<org>/terraform-aws-route53.git?ref=v1.0.0"

  providers = {
    aws    = aws
    aws.dr = aws.dr
  }

  project     = "mtkp"
  environment = "prod"
  region      = "us-east-1"

  public_zone_name  = "mtkp.example.com"
  private_zone_name = "mtkp.internal"

  vpc_ids = [
    { id = "vpc-12345678" }, # region defaults to var.region
  ]

  tags = {
    Owner = "platform-team"
  }
}
```

The module always requires two provider configurations: the default `aws`
provider for the primary region and an `aws.dr` alias for the DR region.
When DR is not enabled (`dr_zone_name = null`), point `aws.dr` at the same
region as the primary — it's a stub configuration and no DR resources will
be materialized.

## Operational defaults

- Two hosted zones (public + private) are created unconditionally. Consumers
  rarely want only one.
- DNSSEC: out of scope for v1.0. Configure manually on the produced zone if
  you need it.
- Records: out of scope. This module produces *zones*. Records come from
  cert-manager, ExternalDNS, or manual provisioning.
- The private zone is attached to all VPCs in `vpc_ids`, each with its own
  region. This works across regions.

## DR region semantics (C-01 design note)

The DR zone is created via the `aws.dr` aliased provider. The DR region is
therefore **whatever region the `aws.dr` provider is configured for** — the
module does not take a separate `dr_region` variable.

This is deliberate. In an earlier draft this module had `var.dr_region`, but
that variable never actually drove the DR zone's region (the aliased provider
did), making it misleading at best and a footgun at worst. Removing it
collapses the surface area to a single source of truth: the provider config.

If you want DR in `us-west-2`, configure your `aws.dr` provider for
`us-west-2`. The module's `Region` tag still tracks `var.region` (the primary)
on every resource it manages; the DR zone's `Type = "public-dr"` tag is how
you distinguish it from the primary public zone.

## Multi-region private zone attachment (C-02 design note)

`var.vpc_ids` is a list of objects of shape `{ id = string, region = optional(string) }`.
Each entry's `region` is used as that attachment's `vpc_region`. When
`region` is omitted, it defaults to `var.region` for the simple
single-region case.

This means you can attach the private zone to VPCs in multiple regions in one
module call:

```hcl
vpc_ids = [
  { id = "vpc-aaaa1111" },                          # uses var.region
  { id = "vpc-bbbb2222", region = "us-west-2" },    # DR region VPC
  { id = "vpc-cccc3333", region = "eu-west-1" },    # EU VPC
]
```

In an earlier draft this module hardcoded `vpc_region = var.region` for every
attachment, which silently broke any multi-region attachment.

## Inputs

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `project` | `string` | — | Required. 3-12 chars, lowercase letters/digits/hyphens. Drives `primary_name` and the Project tag. |
| `environment` | `string` | — | Required. Lowercase letters/digits/hyphens. Drives `primary_name` and the Environment tag. |
| `region` | `string` | — | Required. Primary AWS region (e.g. `us-east-1`). Also the default `vpc_region` for VPC attachment entries that don't specify one. |
| `public_zone_name` | `string` | — | Required. FQDN for the public hosted zone. |
| `private_zone_name` | `string` | — | Required. FQDN for the private hosted zone. |
| `vpc_ids` | `list(object({ id = string, region = optional(string) }))` | — | Required. VPCs to attach the private zone to. `region` defaults to `var.region` when omitted. |
| `dr_zone_name` | `string` | `null` | When set, creates a DR public hosted zone via the `aws.dr` aliased provider. |
| `tags` | `map(string)` | `{}` | Consumer-specific tags merged with the module's spine. |

## Outputs

| Name | Description |
|------|-------------|
| `public_zone_id` | ID of the public hosted zone. |
| `public_zone_name` | Name of the public hosted zone. |
| `private_zone_id` | ID of the private hosted zone. |
| `private_zone_name` | Name of the private hosted zone. |
| `public_name_servers` | Authoritative NS records for the public zone. Paste these into your domain registrar to delegate the zone. |
| `dr_zone_id` | ID of the DR zone (`null` when DR is off). |
| `region` | Echo of the input region. |

The `public_name_servers` output is the killer feature. After applying the
module, the consumer copies these values into their domain registrar's NS
records, which delegates the zone to AWS. Without that delegation, the zone
exists in Route 53 but DNS queries from the public internet don't resolve.

## Examples

- [`examples/main`](./examples/main) — single-region minimal usage.
- [`examples/complete`](./examples/complete) — DR zone enabled and multi-region
  private zone attachment.

## Testing

Three layers per the [testing pyramid](../projects/1-aws-mtkp-terraform-module-library/01-foundations/04-the-testing-pyramid.md):

```bash
# Layer 1 — static analysis (sub-second)
terraform fmt -check -recursive
tflint --config .tflint.hcl
checkov --config-file .checkov.yaml -d .

# Layer 2 — unit tests with mock_provider (<5s)
terraform test

# Layer 3 — integration tests against real AWS (post-merge only)
cd terratest/test && go test -v -timeout 30m ./...
```

## Versioning

See [CHANGELOG.md](./CHANGELOG.md). Tag `v<MAJOR>.<MINOR>.<PATCH>` is the
immutable artifact; the `VERSION` file mirrors the tag and CI enforces
agreement at release.

### Release subtleties

- **Renaming a zone is catastrophic.** Changing `public_zone_name` or
  `private_zone_name` destroys and recreates the zone with a different ID.
  Every record is lost and every cert issued against it is invalid. Major
  bump with a "do not apply this in production without a planned migration"
  note.
- **Adding VPCs to the private zone is safe.** Existing attachments remain.
- **Removing a VPC breaks resolution for that VPC.** The pods in the removed
  VPC stop resolving the platform's internal names. Treat removals carefully.
