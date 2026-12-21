# METADATA
# title: "The rights of garden members"
# description: "Membership is a share in the garden, and a say in it."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-rights-of-garden-members"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "members-rights"
#     title: "The rights of garden members"
#     comments: "file://./comments.md#the-rights-of-garden-members"
#     kind: "statement"
#     topic: "membership"
#     standard: "membership.fairgarden.org/policies/member-rights"
package handbook.serenity.policies["members-rights"]

import rego.v1

# METADATA
# title: "The rights of garden members"
# description: >-
#   Every garden member has a right to a key to the garden gate and tool shed,
#   a garden bed, a vote in what takes place in the garden,
#   and an opportunity to be a garden officer.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "membership"
#   standard: "membership.fairgarden.org/policies/member-rights"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Every garden member has a right to a key to the garden gate and tool shed,
#   a garden bed, a vote in what takes place in the garden,
#   and an opportunity to be a garden officer.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
