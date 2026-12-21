# METADATA
# title: "Garden and community programming"
# description: >-
#   The garden’s programs serve its mission, and go through the same process as
#   anything else.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#garden-and-community-programming"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-programming"
#     title: "Garden and community programming"
#     comments: "file://./comments.md#garden-and-community-programming"
#     kind: "statement"
#     topic: "events"
#     standard: "events.fairgarden.org/policies/programming"
package handbook.carver.policies["garden-programming"]

import rego.v1

# METADATA
# title: "Garden and community programming"
# description: >-
#   Garden and community programming is the events, activities, workshops,
#   projects and programs that further the garden’s mission, for its members,
#   the community, or both: gardening workshops,
#   children’s and educational programs, wellness, volunteering,
#   arts and culture, and community gatherings. Any member may propose it,
#   through the proposal process: an activity is not programming only
#   because a member organizes it.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "events"
#   standard: "events.fairgarden.org/policies/programming"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Garden and community programming is the events, activities, workshops,
#   projects and programs that further the garden’s mission, for its members,
#   the community, or both: gardening workshops,
#   children’s and educational programs, wellness, volunteering,
#   arts and culture, and community gatherings. Any member may propose it,
#   through the proposal process: an activity is not programming only
#   because a member organizes it.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
