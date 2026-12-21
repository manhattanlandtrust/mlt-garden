# METADATA
# title: "The officers"
# description: >-
#   Everyone knows who runs the garden day to day,
#   and brings decisions to the members.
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
#         type: "text"
#         value: "one-year terms"
#     standard: "membership.fairgarden.org/policies/officers"
package handbook.carver.policies["the-officers"]

import rego.v1

# METADATA
# title: "The officers"
# description: >-
#   The garden is led by four officers the membership elects:
#   a Chair, a Vice Chair, a Secretary, and a Treasurer,
#   together Garden Leadership, also called Garden Management
#   or the Executive Committee. They are elected for one-year terms,
#   at the first annual meeting of the garden season, and may be re-elected.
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
#   The garden is led by four officers the membership elects:
#   a Chair, a Vice Chair, a Secretary, and a Treasurer,
#   together Garden Leadership, also called Garden Management
#   or the Executive Committee. They are elected for one-year terms,
#   at the first annual meeting of the garden season, and may be re-elected.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# The term of office
	"term": "one-year terms",
}
