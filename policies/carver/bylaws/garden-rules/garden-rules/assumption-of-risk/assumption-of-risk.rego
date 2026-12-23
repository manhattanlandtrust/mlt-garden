# METADATA
# title: "Assumption of risk"
# description: >-
#   Everyone gardens knowing its risks, and looking out for each other.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#assumption-of-risk"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "assumption-of-risk"
#     title: "Assumption of risk"
#     comments: "file://./comments.md#assumption-of-risk"
#     kind: "statement"
#     topic: "safety"
#     standard: "procedure.fairgarden.org/policies/liability"
package handbook.carver.policies["assumption-of-risk"]

import rego.v1

# METADATA
# title: "Assumption of risk"
# description: >-
#   Gardening has its risks, as injury, and exposure to tools, soil, plants,
#   insects and weather. By keeping their membership,
#   each member assumes the personal risk of garden activities,
#   and holds Carver Community Garden, the Manhattan Land Trust,
#   its volunteers and its leadership harmless from any claim arising from
#   taking part. Members garden safely, and report any hazard to Garden
#   Management at once.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "safety"
#   standard: "procedure.fairgarden.org/policies/liability"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Gardening has its risks, as injury, and exposure to tools, soil, plants,
#   insects and weather. By keeping their membership,
#   each member assumes the personal risk of garden activities,
#   and holds Carver Community Garden, the Manhattan Land Trust,
#   its volunteers and its leadership harmless from any claim arising from
#   taking part. Members garden safely, and report any hazard to Garden
#   Management at once.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
