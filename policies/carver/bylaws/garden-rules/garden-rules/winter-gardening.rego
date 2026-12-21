# METADATA
# title: "Winter gardening"
# description: >-
#   The garden is open through the winter to those
#   who have kept up their membership.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#winter-gardening"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "winter-gardening"
#     title: "Winter gardening"
#     comments: "file://./comments.md#winter-gardening"
#     kind: "statement"
#     topic: "spaces"
#     terms:
#       - id: "winter-start"
#         label: "When winter gardening begins"
#         type: "text"
#         value: "November 1"
#     standard: "operations.fairgarden.org/policies/winter-access"
package handbook.carver.policies["winter-gardening"]

import rego.v1

# METADATA
# title: "Winter gardening"
# description: >-
#   Winter gardening begins November 1 and costs the winter renewal fee.
#   Eligibility for it, or any renewal, depends on the member having met
#   every requirement.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "spaces"
#   terms:
#     - "winter-start"
#   standard: "operations.fairgarden.org/policies/winter-access"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Winter gardening begins November 1 and costs the winter renewal fee.
#   Eligibility for it, or any renewal, depends on the member having met
#   every requirement.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# When winter gardening begins
	"winter-start": "November 1",
}
