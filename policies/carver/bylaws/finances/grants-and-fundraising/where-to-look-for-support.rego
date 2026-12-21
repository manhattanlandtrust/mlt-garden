# METADATA
# title: "Where to look for support"
# description: "Members know where help can be found."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#where-to-look-for-support"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "where-to-look-for-support"
#     title: "Where to look for support"
#     comments: "file://./comments.md#where-to-look-for-support"
#     kind: "statement"
#     topic: "other"
#     standard: "procedure.fairgarden.org/policies/outside-help"
package handbook.carver.policies["where-to-look-for-support"]

import rego.v1

# METADATA
# title: "Where to look for support"
# description: >-
#   Green Guerillas and GreenThumb can sometimes supply lumber
#   and building materials when the garden presents a solid written plan;
#   MLT can make an introduction.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "other"
#   standard: "procedure.fairgarden.org/policies/outside-help"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Green Guerillas and GreenThumb can sometimes supply lumber
#   and building materials when the garden presents a solid written plan;
#   MLT can make an introduction.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
