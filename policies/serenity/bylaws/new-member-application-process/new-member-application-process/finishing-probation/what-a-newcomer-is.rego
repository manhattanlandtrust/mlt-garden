# METADATA
# title: "What a newcomer is at first"
# description: "Everybody knows where they stand."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#what-a-newcomer-is-at-first"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "what-a-newcomer-is"
#     title: "What a newcomer is at first"
#     comments: "file://./comments.md#what-a-newcomer-is-at-first"
#     kind: "choice"
#     topic: "membership"
#     lead: "Somebody who joins is, at first,"
#     facts: []
#     outcomes:
#       - {id: "active", label: "a member"}
#       - {id: "probationary", label: "a participant, on probation"}
#     cases: []
#     otherwise: "probationary"
#     standard: "membership.fairgarden.org/policies/starting-status"
package handbook.serenity.policies["what-a-newcomer-is"]

import rego.v1

# METADATA
# title: "What a newcomer is at first"
# description: "Somebody who joins is, at first, a participant, on probation."
# entrypoint: true
# custom:
#   kind: choice
#   topic: "membership"
#   facts: []
#   standard: "membership.fairgarden.org/policies/starting-status"
decision := {"outcome": outcome, "label": label, "missing": missing}

# It reads no facts, so none can be missing.
missing := []

# The first case that fits is the answer, and otherwise the last.
first_fit := "probationary"

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {"active": "a member", "probationary": "a participant, on probation"}
