# METADATA
# title: "The annual budget"
# description: "The year’s money is planned, as the garden’s sponsor requires."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-annual-budget"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-annual-budget"
#     title: "The annual budget"
#     comments: "file://./comments.md#the-annual-budget"
#     kind: "statement"
#     topic: "money"
#     standard: "finances.fairgarden.org/policies/budget-preparation"
package handbook.carver.policies["the-annual-budget"]

import rego.v1

# METADATA
# title: "The annual budget"
# description: >-
#   The Treasurer prepares an annual budget for the membership,
#   reviewed with the Executive Committee, and submits it to MLT for review,
#   aligned to MLT’s fiscal year, May 1 to April 30.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "money"
#   standard: "finances.fairgarden.org/policies/budget-preparation"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The Treasurer prepares an annual budget for the membership,
#   reviewed with the Executive Committee, and submits it to MLT for review,
#   aligned to MLT’s fiscal year, May 1 to April 30.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
