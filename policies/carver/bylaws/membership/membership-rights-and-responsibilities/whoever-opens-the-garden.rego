# METADATA
# title: "Whoever opens the garden"
# description: "The garden open is the garden looked after."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#whoever-opens-the-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "whoever-opens-the-garden"
#     title: "Whoever opens the garden"
#     comments: "file://./comments.md#whoever-opens-the-garden"
#     kind: "statement"
#     topic: "spaces"
#     standard: "operations.fairgarden.org/policies/opening-duties"
package handbook.carver.policies["whoever-opens-the-garden"]

import rego.v1

# METADATA
# title: "Whoever opens the garden"
# description: >-
#   Whoever opens the garden is responsible for all garden property
#   and everyone present, and uses caution if intervening in any conflict.
#   They log their arrival, greet visitors, and sign out when they leave.
#   Only one member keeps the garden open at a time:
#   when two or more are there, they split the hours evenly,
#   except that a member opening in their scheduled time keeps those hours.
#   In bad weather, or an unexpected conflict, they email the garden to cancel.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "spaces"
#   standard: "operations.fairgarden.org/policies/opening-duties"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Whoever opens the garden is responsible for all garden property
#   and everyone present, and uses caution if intervening in any conflict.
#   They log their arrival, greet visitors, and sign out when they leave.
#   Only one member keeps the garden open at a time:
#   when two or more are there, they split the hours evenly,
#   except that a member opening in their scheduled time keeps those hours.
#   In bad weather, or an unexpected conflict, they email the garden to cancel.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
