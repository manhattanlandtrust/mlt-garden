# METADATA
# title: "The garden’s seasons"
# description: >-
#   Everyone knows when the garden is in season,
#   and when it is open for early plantings.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-gardens-seasons"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-gardens-seasons"
#     title: "The garden’s seasons"
#     comments: "file://./comments.md#the-gardens-seasons"
#     kind: "statement"
#     topic: "spaces"
#     terms:
#       - id: "summer"
#         label: "The summer season"
#         type: "text"
#         value: "April through November"
#       - id: "winter"
#         label: "The winter season"
#         type: "text"
#         value: "December through March"
#     standard: "operations.fairgarden.org/policies/seasons"
package handbook.carver.policies["the-gardens-seasons"]

import rego.v1

# METADATA
# title: "The garden’s seasons"
# description: >-
#   The summer gardening season runs April through November.
#   A separate winter season runs December through March,
#   providing access for early plantings.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "spaces"
#   terms:
#     - "summer"
#     - "winter"
#   standard: "operations.fairgarden.org/policies/seasons"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The summer gardening season runs April through November.
#   A separate winter season runs December through March,
#   providing access for early plantings.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# The summer season
	"summer": "April through November",
	# The winter season
	"winter": "December through March",
}
