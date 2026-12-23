# METADATA
# title: "Reporting outside help"
# description: >-
#   One person keeps track of what the garden is offered, and by whom.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#reporting-outside-help"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "reporting-outside-help"
#     title: "Reporting outside help"
#     comments: "file://./comments.md#reporting-outside-help"
#     kind: "statement"
#     topic: "communications"
#     standard: "procedure.fairgarden.org/policies/outside-help"
package handbook.serenity.policies["reporting-outside-help"]

import rego.v1

# METADATA
# title: "Reporting outside help"
# description: >-
#   The Contact Person is the garden’s contact with the greening groups,
#   shares what they say with the members, and reports regularly on the garden’s
#   communications with them. Every member reports any aid
#   or assistance from umbrella groups to the Contact Person.
#   The Contact Person is not an executive position.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "communications"
#   standard: "procedure.fairgarden.org/policies/outside-help"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The Contact Person is the garden’s contact with the greening groups,
#   shares what they say with the members, and reports regularly on the garden’s
#   communications with them. Every member reports any aid
#   or assistance from umbrella groups to the Contact Person.
#   The Contact Person is not an executive position.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
