# METADATA
# title: "Holding a leadership meeting"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "holding-a-leadership-meeting"
#     title: "Holding a leadership meeting"
#     purpose: "file://./comments.md#purpose"
#     trigger: "Every other month in the summer season,
#       or as needed in the winter"
#     outcome: "The leadership has met, with every member welcome"
#     steps:
#       - id: "meet"
#         actor: "Garden Leadership"
#         action: "meets, and any member may attend"
#         policies: []
#       - id: "plan"
#         actor: "Garden Leadership"
#         action: "at or beside the annual membership meeting,
#           reviews the past season and sets the coming year’s priorities
#           and budget"
#         policies: []
#     carriesOut:
#       policy: "the-leaderships-meetings"
#       term: "leadership-meetings"
package handbook.carver.procedures["holding-a-leadership-meeting"]

import rego.v1

# The procedure, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.procedure
}

id := record.id
title := record.title

# METADATA
# description: >-
#   The leadership meets in the open, on schedule,
#   and plans the year at the annual meeting.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps
carries_out := record.carriesOut

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "holding-a-leadership-meeting-meet":
#       says: "Holding a leadership meeting: meets, and any member may attend"
#       outcome: "garden-leadership"
#       label: "garden Leadership"
#     "holding-a-leadership-meeting-plan":
#       says: "Holding a leadership meeting: at or beside the annual membership
#         meeting, reviews the past season and sets the coming year’s priorities
#         and budget"
#       outcome: "garden-leadership"
#       label: "garden Leadership"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
