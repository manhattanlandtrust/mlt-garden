# METADATA
# title: "The rights of members"
# description: "Membership is a plot, a key and a say."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-rights-of-members"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "members-rights"
#     title: "The rights of members"
#     comments: "file://./comments.md#the-rights-of-members"
#     kind: "statement"
#     topic: "membership"
#     standard: "membership.fairgarden.org/policies/member-rights"
package handbook.carver.policies["members-rights"]

import rego.v1

# METADATA
# title: "The rights of members"
# description: >-
#   A member in good standing may rent and tend one plot for the season,
#   and request a second; decide what to plant in it,
#   within the organic and planting rules; enter the garden during open hours to
#   tend it, and take home its harvest; use the communal tools
#   and shared resources, within the rules; hold the lock combination for the
#   season; and cast one vote on matters put to the membership.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "membership"
#   standard: "membership.fairgarden.org/policies/member-rights"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   A member in good standing may rent and tend one plot for the season,
#   and request a second; decide what to plant in it,
#   within the organic and planting rules; enter the garden during open hours to
#   tend it, and take home its harvest; use the communal tools
#   and shared resources, within the rules; hold the lock combination for the
#   season; and cast one vote on matters put to the membership.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
