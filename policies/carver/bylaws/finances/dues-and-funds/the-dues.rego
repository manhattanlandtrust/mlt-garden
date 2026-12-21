# METADATA
# title: "The dues"
# description: >-
#   Everyone pays their share, the same way, and the garden’s money is kept as
#   its sponsor requires.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-dues"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-dues"
#     title: "The dues"
#     comments: "file://./comments.md#the-dues"
#     kind: "statement"
#     topic: "money"
#     terms:
#       - id: "summer-dues"
#         label: "The dues for the summer season, per plot"
#         type: "money"
#         value: 60
#       - id: "winter-dues"
#         label: "The winter renewal fee"
#         type: "money"
#         value: 10
#     standard: "membership.fairgarden.org/policies/dues"
package handbook.carver.policies["the-dues"]

import rego.v1

# METADATA
# title: "The dues"
# description: >-
#   Membership dues are $60 per plot, per summer season;
#   the winter season is a $10 renewal fee only.
#   Dues are paid by cash or Zelle to the garden,
#   noting the member’s name and the amount. The garden operates under its
#   Fiscal Sponsorship Agreement with MLT, which holds its funds;
#   donations go to MLT for the garden’s benefit.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "money"
#   terms:
#     - "summer-dues"
#     - "winter-dues"
#   standard: "membership.fairgarden.org/policies/dues"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Membership dues are $60 per plot, per summer season;
#   the winter season is a $10 renewal fee only.
#   Dues are paid by cash or Zelle to the garden,
#   noting the member’s name and the amount. The garden operates under its
#   Fiscal Sponsorship Agreement with MLT, which holds its funds;
#   donations go to MLT for the garden’s benefit.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# The dues for the summer season, per plot
	"summer-dues": 60,
	# The winter renewal fee
	"winter-dues": 10,
}
