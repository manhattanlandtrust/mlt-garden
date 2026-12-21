# METADATA
# title: "Keeping up the garden"
# description: >-
#   The garden, and the sidewalk in front of it, are everyone’s to look after.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#keeping-up-the-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "keeping-up-the-garden"
#     title: "Keeping up the garden"
#     comments: "file://./comments.md#keeping-up-the-garden"
#     kind: "statement"
#     topic: "spaces"
#     terms:
#       - id: "cleanup"
#         label: "Clean up, on Saturday mornings"
#         type: "schedule"
#         value:
#           every: 1
#           unit: "week"
#           months:
#             - "april"
#             - "may"
#             - "june"
#             - "july"
#             - "august"
#             - "september"
#             - "october"
#     standard: "operations.fairgarden.org/policies/looking-after"
package handbook.serenity.policies["keeping-up-the-garden"]

import rego.v1

# METADATA
# title: "Keeping up the garden"
# description: >-
#   All members help keep the garden well maintained and free of trash
#   and debris, and the garden group maintains the outside sidewalk area.
#   General clean up and informal meetings are held every week from April to
#   October, as needed, at a time the Garden Membership decides.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "spaces"
#   terms:
#     - "cleanup"
#   standard: "operations.fairgarden.org/policies/looking-after"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   All members help keep the garden well maintained and free of trash
#   and debris, and the garden group maintains the outside sidewalk area.
#   General clean up and informal meetings are held every week from April to
#   October, as needed, at a time the Garden Membership decides.
statement := said.description if said := rego.metadata.rule()

# What it settles.
# METADATA
# custom:
#   terms:
#     cleanup:
#       every: 1
#       unit: "week"
#       months:
#         - "april"
#         - "may"
#         - "june"
#         - "july"
#         - "august"
#         - "september"
#         - "october"
terms := said.custom.terms if said := rego.metadata.rule()
