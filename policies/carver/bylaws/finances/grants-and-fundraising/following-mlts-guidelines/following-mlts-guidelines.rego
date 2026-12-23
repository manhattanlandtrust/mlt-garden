# METADATA
# title: "Following MLT’s guidelines"
# description: "Money raised for the garden is raised as its sponsor allows."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#following-mlts-guidelines"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "following-mlts-guidelines"
#     title: "Following MLT’s guidelines"
#     comments: "file://./comments.md#following-mlts-guidelines"
#     kind: "statement"
#     topic: "money"
#     standard: "finances.fairgarden.org/policies/sponsor-guidelines"
package handbook.carver.policies["following-mlts-guidelines"]

import rego.v1

# METADATA
# title: "Following MLT’s guidelines"
# description: >-
#   Grants, and fundraising and revenue-generating events,
#   follow MLT’s guidelines and rules.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "money"
#   standard: "finances.fairgarden.org/policies/sponsor-guidelines"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Grants, and fundraising and revenue-generating events,
#   follow MLT’s guidelines and rules.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
