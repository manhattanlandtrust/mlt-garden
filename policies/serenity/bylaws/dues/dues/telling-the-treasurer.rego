# METADATA
# title: "Telling the treasurer"
# description: "Someone always knows where the garden’s money is."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#telling-the-treasurer"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "telling-the-treasurer"
#     title: "Telling the treasurer"
#     comments: "file://./comments.md#telling-the-treasurer"
#     kind: "statement"
#     topic: "money"
#     standard: "finances.fairgarden.org/policies/transaction-records"
package handbook.serenity.policies["telling-the-treasurer"]

import rego.v1

# METADATA
# title: "Telling the treasurer"
# description: >-
#   All garden funds, dues among them, are deposited in the garden’s non-profit
#   bank account, and the treasurer is told of every financial transaction,
#   so they can keep an accurate record.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "money"
#   standard: "finances.fairgarden.org/policies/transaction-records"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   All garden funds, dues among them, are deposited in the garden’s non-profit
#   bank account, and the treasurer is told of every financial transaction,
#   so they can keep an accurate record.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
