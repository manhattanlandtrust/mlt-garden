# METADATA
# title: "The organizer’s part"
# description: >-
#   Every activity has someone who answers for it, from setup to cleanup.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-organizers-part"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-organizers-part"
#     title: "The organizer’s part"
#     comments: "file://./comments.md#the-organizers-part"
#     kind: "statement"
#     topic: "events"
#     standard: "events.fairgarden.org/policies/organizer-duties"
package handbook.carver.policies["the-organizers-part"]

import rego.v1

# METADATA
# title: "The organizer’s part"
# description: >-
#   The member who submits an approved proposal organizes it,
#   unless another person is designated and approved.
#   The organizer keeps to the proposal, gets the permits and approvals,
#   oversees setup and cleanup, removes its trash and materials,
#   and leaves the garden as it was. Every event, program, private activity,
#   partnership and sponsorship keeps to these bylaws, MLT’s requirements,
#   and New York City’s rules.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "events"
#   standard: "events.fairgarden.org/policies/organizer-duties"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The member who submits an approved proposal organizes it,
#   unless another person is designated and approved.
#   The organizer keeps to the proposal, gets the permits and approvals,
#   oversees setup and cleanup, removes its trash and materials,
#   and leaves the garden as it was. Every event, program, private activity,
#   partnership and sponsorship keeps to these bylaws, MLT’s requirements,
#   and New York City’s rules.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
