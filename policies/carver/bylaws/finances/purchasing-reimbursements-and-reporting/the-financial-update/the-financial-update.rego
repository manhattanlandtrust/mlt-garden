# METADATA
# title: "The financial update"
# description: "Everyone sees the garden’s money, every month."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-financial-update"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-financial-update"
#     title: "The financial update"
#     comments: "file://./comments.md#the-financial-update"
#     kind: "statement"
#     topic: "money"
#     standard: "finances.fairgarden.org/policies/financial-updates"
package handbook.carver.policies["the-financial-update"]

import rego.v1

# METADATA
# title: "The financial update"
# description: >-
#   The Treasurer presents a financial update, the income,
#   expenses and current balance, at every membership meeting.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "money"
#   standard: "finances.fairgarden.org/policies/financial-updates"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The Treasurer presents a financial update, the income,
#   expenses and current balance, at every membership meeting.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
