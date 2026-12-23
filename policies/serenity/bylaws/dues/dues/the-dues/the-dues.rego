# METADATA
# title: "The dues"
# description: "Every member chips in."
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
#       - {id: "dues", label: "The yearly dues", type: "money", value: 10}
#     standard: "membership.fairgarden.org/policies/dues"
package handbook.serenity.policies["the-dues"]

import rego.v1

# METADATA
# title: "The dues"
# description: >-
#   Dues are $10 a year for each garden member, paid at the first meeting of
#   the season.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "money"
#   terms:
#     - "dues"
#   standard: "membership.fairgarden.org/policies/dues"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Dues are $10 a year for each garden member, paid at the first meeting of
#   the season.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# The yearly dues
	"dues": 10,
}
