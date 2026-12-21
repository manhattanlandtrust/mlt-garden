# METADATA
# title: "What sponsorship gives"
# description: "A sponsor is a friend of the garden, never its owner."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#what-sponsorship-gives"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "what-sponsorship-gives"
#     title: "What sponsorship gives"
#     comments: "file://./comments.md#what-sponsorship-gives"
#     kind: "statement"
#     topic: "membership"
#     terms:
#       - id: "review"
#         label: "How often sponsorships are reviewed"
#         type: "text"
#         value: "annually"
#     standard: "membership.fairgarden.org/policies/sponsorship-terms"
package handbook.carver.policies["what-sponsorship-gives"]

import rego.v1

# METADATA
# title: "What sponsorship gives"
# description: >-
#   Sponsored status gives an organization no ownership of Garden space,
#   no permanent right to a plot, no exclusive use of the Garden,
#   and no authority to act on behalf of Carver Community Garden;
#   it does not entitle it to a plot. Sponsored-organization arrangements are
#   reviewed annually, and may be renewed, modified, or discontinued.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "membership"
#   terms:
#     - "review"
#   standard: "membership.fairgarden.org/policies/sponsorship-terms"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Sponsored status gives an organization no ownership of Garden space,
#   no permanent right to a plot, no exclusive use of the Garden,
#   and no authority to act on behalf of Carver Community Garden;
#   it does not entitle it to a plot. Sponsored-organization arrangements are
#   reviewed annually, and may be renewed, modified, or discontinued.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# How often sponsorships are reviewed
	"review": "annually",
}
