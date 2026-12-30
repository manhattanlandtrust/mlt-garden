# METADATA
# title: "The officers"
# description: "Everyone knows who answers for the garden, and for how long."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-officers"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-officers"
#     title: "The officers"
#     comments: "file://./comments.md#the-officers"
#     kind: "statement"
#     topic: "officers"
#     terms:
#       - id: "term"
#         label: "The term of office"
#         type: "number"
#         value: 1
#         unit: "year"
#     standard: "membership.fairgarden.org/policies/officers"
package handbook.serenity.policies["the-officers"]

import rego.v1

# METADATA
# title: "The officers"
# description: >-
#   The garden’s officers are the President, the Vice-President,
#   the Secretary and the Treasurer. Each is elected for 1 year,
#   at the first general meeting of the season.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "officers"
#   terms:
#     - "term"
#   standard: "membership.fairgarden.org/policies/officers"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The garden’s officers are the President, the Vice-President,
#   the Secretary and the Treasurer. Each is elected for 1 year,
#   at the first general meeting of the season.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# The term of office
	"term": 1,
}
