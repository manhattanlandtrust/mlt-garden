# METADATA
# title: "Reviewing the books"
# description: >-
#   The garden’s money, and its officers, are protected by more than one pair
#   of eyes.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#reviewing-the-books"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "reviewing-the-books"
#     title: "Reviewing the books"
#     comments: "file://./comments.md#reviewing-the-books"
#     kind: "statement"
#     topic: "money"
#     standard: "finances.fairgarden.org/policies/oversight"
package handbook.carver.policies["reviewing-the-books"]

import rego.v1

# METADATA
# title: "Reviewing the books"
# description: >-
#   The Treasurer is not the only one who sees the garden’s finances:
#   the Chair, or another officer chosen to, reviews the financial
#   records periodically.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "money"
#   standard: "finances.fairgarden.org/policies/oversight"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The Treasurer is not the only one who sees the garden’s finances:
#   the Chair, or another officer chosen to, reviews the financial
#   records periodically.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
