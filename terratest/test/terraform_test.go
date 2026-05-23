package test

import (
	"fmt"
	"os"
	"strings"
	"testing"

	"github.com/gruntwork-io/terratest/modules/random"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// TestRoute53DefaultApply is the canonical happy-path Terratest. It applies
// the module with the minimum required inputs, asserts that the public zone's
// authoritative name servers are populated (Route 53 always allocates 4), then
// destroys.
//
// A pre-existing VPC is required for the private zone attachment; pass its ID
// via the TEST_VPC_ID environment variable. Without it, the test skips.
func TestRoute53DefaultApply(t *testing.T) {
	t.Parallel()

	vpcID := os.Getenv("TEST_VPC_ID")
	if vpcID == "" {
		t.Skip("TEST_VPC_ID not set; skipping")
	}

	envName := fmt.Sprintf("ci-%s", strings.ToLower(random.UniqueId()))
	region := "us-east-1"

	publicZoneName := fmt.Sprintf("tt-%s.example.invalid", envName)
	privateZoneName := fmt.Sprintf("tt-%s.internal.invalid", envName)

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../plan",
		Vars: map[string]interface{}{
			"project":           "tt",
			"environment":       envName,
			"region":            region,
			"public_zone_name":  publicZoneName,
			"private_zone_name": privateZoneName,
			"vpc_ids": []map[string]interface{}{
				{"id": vpcID},
			},
		},
		NoColor: true,
	})

	defer terraform.Destroy(t, terraformOptions)

	terraform.InitAndApply(t, terraformOptions)

	publicNS := terraform.OutputList(t, terraformOptions, "public_name_servers")
	require.Len(t, publicNS, 4, "Route 53 public zones get exactly 4 name servers")
	for _, ns := range publicNS {
		assert.Contains(t, ns, "awsdns", "every NS hostname should reference AWS DNS")
	}

	publicZoneID := terraform.Output(t, terraformOptions, "public_zone_id")
	assert.NotEmpty(t, publicZoneID, "public_zone_id should be populated")

	privateZoneID := terraform.Output(t, terraformOptions, "private_zone_id")
	assert.NotEmpty(t, privateZoneID, "private_zone_id should be populated")

	drZoneID := terraform.Output(t, terraformOptions, "dr_zone_id")
	assert.Empty(t, drZoneID, "dr_zone_id should be empty when DR is not enabled")
}

// TestRoute53DREnabled exercises both the DR zone (C-01) and multi-region
// VPC attachment (C-02). Requires two pre-existing VPCs — one in the primary
// region (TEST_VPC_ID) and one in the DR region (TEST_DR_VPC_ID).
func TestRoute53DREnabled(t *testing.T) {
	t.Parallel()

	primaryVPC := os.Getenv("TEST_VPC_ID")
	drVPC := os.Getenv("TEST_DR_VPC_ID")
	if primaryVPC == "" || drVPC == "" {
		t.Skip("TEST_VPC_ID and TEST_DR_VPC_ID must both be set; skipping")
	}

	envName := fmt.Sprintf("ci-%s", strings.ToLower(random.UniqueId()))
	primaryRegion := "us-east-1"
	drRegion := "us-west-2"

	publicZoneName := fmt.Sprintf("tt-%s.example.invalid", envName)
	privateZoneName := fmt.Sprintf("tt-%s.internal.invalid", envName)
	drZoneName := fmt.Sprintf("dr-tt-%s.example.invalid", envName)

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../plan",
		Vars: map[string]interface{}{
			"project":           "tt",
			"environment":       envName,
			"region":            primaryRegion,
			"dr_region":         drRegion,
			"public_zone_name":  publicZoneName,
			"private_zone_name": privateZoneName,
			"dr_zone_name":      drZoneName,
			"vpc_ids": []map[string]interface{}{
				{"id": primaryVPC},
				{"id": drVPC, "region": drRegion},
			},
		},
		NoColor: true,
	})

	defer terraform.Destroy(t, terraformOptions)

	terraform.InitAndApply(t, terraformOptions)

	drZoneID := terraform.Output(t, terraformOptions, "dr_zone_id")
	assert.NotEmpty(t, drZoneID, "dr_zone_id should be populated when DR is enabled")

	privateZoneID := terraform.Output(t, terraformOptions, "private_zone_id")
	assert.NotEmpty(t, privateZoneID, "private_zone_id should be populated")
}
