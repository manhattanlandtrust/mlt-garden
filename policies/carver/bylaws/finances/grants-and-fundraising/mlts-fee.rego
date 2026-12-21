# METADATA
# title: "MLT’s fee"
# description: "Everyone knows what of a donation reaches the garden."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#mlts-fee"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "mlts-fee"
#     title: "MLT’s fee"
#     comments: "file://./comments.md#mlts-fee"
#     kind: "statement"
#     topic: "money"
#     terms:
#       - id: "fee"
#         label: "MLT’s administrative fee"
#         type: "text"
#         value: "10%"
#     standard: "donations.fairgarden.org/policies/sponsor-fee"
package handbook.carver.policies["mlts-fee"]

import rego.v1

# METADATA
# title: "MLT’s fee"
# description: >-
#   MLT retains a 10% administrative fee on donations, to cover processing,
#   compliance, and stewardship of funds.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "money"
#   terms:
#     - "fee"
#   standard: "donations.fairgarden.org/policies/sponsor-fee"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   MLT retains a 10% administrative fee on donations, to cover processing,
#   compliance, and stewardship of funds.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# MLT’s administrative fee
	"fee": "10%",
}
