# METADATA
# title: "Joining the garden"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "joining-the-garden"
#     title: "Joining the garden"
#     purpose: "file://./comments.md#purpose"
#     trigger: "Someone wants to become a member for a season"
#     outcome: "They are a member, with a plot and the combination"
#     steps:
#       - id: "hours"
#         actor: "The newcomer"
#         action: "completes 90 minutes of volunteer hours, joins a committee,
#           and attends a garden meeting"
#         policies: []
#       - id: "early"
#         actor: "The Executive Committee"
#         action: "agrees whether they may reserve a plot early,
#           if only hours or a meeting is left and the next chance is
#           weeks away"
#         policies:
#           - policy: "reserving-a-plot-early"
#             otherwise: "They wait for the next workday or meeting."
#       - id: "pay"
#         actor: "The newcomer"
#         action: "pays the seasonal plot fee, completes the membership form,
#           and agrees to the bylaws and rules"
#         policies:
#           - policy: "becoming-a-member"
#             otherwise: "Tell them what is left."
#       - id: "combination"
#         actor: "Garden Leadership"
#         action: "gives them the season’s lock combination"
#         policies: [{policy: "getting-the-combination", otherwise: "Not yet."}]
#       - id: "plot"
#         actor: "Garden Leadership"
#         action: "assigns them a plot"
#         policies:
#           - policy: "assigning-a-plot"
#             otherwise: "Add them to the waitlist."
package handbook.carver.procedures["joining-the-garden"]

import rego.v1

# The procedure, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.procedure
}

id := record.id
title := record.title

# METADATA
# description: "Everyone joins the same way, and knows what it takes."
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "joining-the-garden-hours":
#       says: "Joining the garden: completes 90 minutes of volunteer hours,
#         joins a committee, and attends a garden meeting"
#       outcome: "the-newcomer"
#       label: "the newcomer"
#     "joining-the-garden-early":
#       says: "Joining the garden: agrees whether they may reserve a plot early,
#         if only hours or a meeting is left and the next chance is weeks away"
#       outcome: "executive"
#       label: "the Executive Committee"
#       authority: "executive"
#     "joining-the-garden-pay":
#       says: "Joining the garden: pays the seasonal plot fee,
#         completes the membership form, and agrees to the bylaws and rules"
#       outcome: "the-newcomer"
#       label: "the newcomer"
#     "joining-the-garden-combination":
#       says: "Joining the garden: gives them the season’s lock combination"
#       outcome: "garden-leadership"
#       label: "garden Leadership"
#     "joining-the-garden-plot":
#       says: "Joining the garden: assigns them a plot"
#       outcome: "garden-leadership"
#       label: "garden Leadership"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
