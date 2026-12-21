# METADATA
# title: "Carver Community Garden"
# custom:
#   organization:
#     name: "Carver Community Garden"
#     namespace: "carver"
#     tenants: ["carver"]
#     currency: "USD"
#     executive: "Executive Committee"
#     timeZone: "America/New_York"
#     policyChanges: {approvals: 1}
#     origins:
#       - id: "mlt"
#         name: "The Manhattan Land Trust"
#         kind: "parent"
#         folder: "../../parents/manhattanlandtrust/org/policies"
#         links:
#           "TPL Garden License Agreement": "membership/license-agreement"
#           "TPL License Agreement": "membership/license-agreement"
#           "Fiscal Sponsorship Agreement with MLT": "board/fiscal-sponsorship-agreement"
#           "Manhattan Land Trust Agreement for the use of land as a community garden": "membership/license-agreement"
#           "Manhattan Land Trust (MLT) license agreement": "membership/license-agreement"
#           "MLT license agreement": "membership/license-agreement"
#           "MLT’s License Agreement": "membership/license-agreement"
#           "MLT’s Fiscal Sponsorship Agreement": "board/fiscal-sponsorship-agreement"
#           "MLT’s Quarterly Reporting Policy": "board/garden-quarterly-reports"
#           "MLT’s Garden Annual Budget Policy": "board/garden-annual-budget"
#           "MLT’s petty cash procedures": "board/garden-petty-cash"
#           "MLT’s Financial Requests & Approvals Policy": "board/garden-requests-and-approvals"
#           "MLT’s bylaws": "bylaws"
package handbook.carver.organization

import rego.v1

# The organization, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.organization
}

name := record.name
namespace := record.namespace
tenants := record.tenants
currency := record.currency
executive := record.executive
time_zone := record.timeZone
policy_changes := record.policyChanges
origins := record.origins

# Worked out from it: never read back.

responsible_otherwise := {"outcome": "executive", "label": "the Executive Committee", "authority": "executive"}

step_otherwise := {"outcome": "nobody-in-particular", "label": "nobody in particular"}
