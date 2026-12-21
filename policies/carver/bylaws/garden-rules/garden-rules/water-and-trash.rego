# METADATA
# title: "Water and trash"
# description: "No water is wasted, and nothing invites pests."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#water-and-trash"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "water-and-trash"
#     title: "Water and trash"
#     comments: "file://./comments.md#water-and-trash"
#     kind: "statement"
#     topic: "spaces"
#     standard: "operations.fairgarden.org/policies/water-and-litter"
package handbook.carver.policies["water-and-trash"]

import rego.v1

# METADATA
# title: "Water and trash"
# description: >-
#   Keep the hose wound and the water off when not in use,
#   double- and triple-checking it is off before leaving;
#   store watering cans upside down on the rack,
#   so mosquitoes find no standing water. Collect litter in trash bags,
#   closed against pests and rodents; sticks, weeds and leaves go to compost,
#   not the trash.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "spaces"
#   standard: "operations.fairgarden.org/policies/water-and-litter"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Keep the hose wound and the water off when not in use,
#   double- and triple-checking it is off before leaving;
#   store watering cans upside down on the rack,
#   so mosquitoes find no standing water. Collect litter in trash bags,
#   closed against pests and rodents; sticks, weeds and leaves go to compost,
#   not the trash.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
