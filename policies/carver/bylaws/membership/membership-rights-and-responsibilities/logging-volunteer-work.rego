# METADATA
# title: "Logging volunteer work"
# description: "Everyone’s work is seen, and counted."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#logging-volunteer-work"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "logging-volunteer-work"
#     title: "Logging volunteer work"
#     comments: "file://./comments.md#logging-volunteer-work"
#     kind: "statement"
#     topic: "volunteers"
#     standard: "membership.fairgarden.org/policies/volunteer-logging"
package handbook.carver.policies["logging-volunteer-work"]

import rego.v1

# METADATA
# title: "Logging volunteer work"
# description: >-
#   Volunteer work is anything others would find valuable
#   that needs your active attention: sweeping, watering, picking up litter,
#   committee tasks, planning, helping hold an event.
#   It counts only once logged, in the binder in the gazebo
#   or on the Google Form, with its start time; members are reminded to log
#   their hours, and the whiteboard in the gazebo shows the week’s focus.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "volunteers"
#   standard: "membership.fairgarden.org/policies/volunteer-logging"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Volunteer work is anything others would find valuable
#   that needs your active attention: sweeping, watering, picking up litter,
#   committee tasks, planning, helping hold an event.
#   It counts only once logged, in the binder in the gazebo
#   or on the Google Form, with its start time; members are reminded to log
#   their hours, and the whiteboard in the gazebo shows the week’s focus.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
