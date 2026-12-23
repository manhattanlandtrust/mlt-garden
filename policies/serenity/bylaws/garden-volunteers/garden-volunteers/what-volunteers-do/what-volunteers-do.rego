# METADATA
# title: "What volunteers do"
# description: "Anyone can help the garden, without taking on all of it."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#what-volunteers-do"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "what-volunteers-do"
#     title: "What volunteers do"
#     comments: "file://./comments.md#what-volunteers-do"
#     kind: "statement"
#     topic: "membership"
#     standard: "membership.fairgarden.org/policies/volunteers"
package handbook.serenity.policies["what-volunteers-do"]

import rego.v1

# METADATA
# title: "What volunteers do"
# description: >-
#   Volunteers do not have the same level of responsibilities as garden members:
#   they do not pay dues, attend meetings, or represent the garden at Land Trust
#   or outside community meetings. They have less priority for bed space,
#   and receive a key only at the discretion of the garden group.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "membership"
#   standard: "membership.fairgarden.org/policies/volunteers"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Volunteers do not have the same level of responsibilities as garden members:
#   they do not pay dues, attend meetings, or represent the garden at Land Trust
#   or outside community meetings. They have less priority for bed space,
#   and receive a key only at the discretion of the garden group.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
