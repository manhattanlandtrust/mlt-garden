# METADATA
# title: "Dealing with a problem"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "dealing-with-a-problem"
#     title: "Dealing with a problem"
#     purpose: "file://./comments.md#purpose"
#     trigger: "There is a problem in the garden, or with a Garden Member"
#     outcome: "The problem is corrected, or the members decide what happens"
#     steps:
#       - id: "raise"
#         actor: "Whoever sees it"
#         action: "brings it up at a garden meeting"
#         policies: []
#       - id: "preside"
#         actor: "The members"
#         action: "see who presides over it"
#         policies: [{policy: "who-presides-over-a-grievance"}]
#       - id: "tell"
#         actor: "The presiding officer"
#         action: "tells the member of the problem, hears them,
#           asks what help they need, and the members set a cure period"
#         policies: []
#       - id: "vote"
#         actor: "The General Membership"
#         action: "votes on what happens if the problem continues after the
#           cure period"
#         policies:
#           - policy: "suspending-or-removing-a-member"
#             otherwise: "The cure period goes on."
package handbook.serenity.procedures["dealing-with-a-problem"]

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
#   A problem with a member is dealt with fairly, in the open, and in steps.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "dealing-with-a-problem-raise":
#       says: "Dealing with a problem: brings it up at a garden meeting"
#       outcome: "whoever-sees-it"
#       label: "whoever sees it"
#     "dealing-with-a-problem-preside":
#       says: "Dealing with a problem: see who presides over it"
#       outcome: "membership"
#       label: "the members"
#       authority: "membership"
#     "dealing-with-a-problem-tell":
#       says: "Dealing with a problem: tells the member of the problem,
#         hears them, asks what help they need, and the members set a
#         cure period"
#       outcome: "the-presiding-officer"
#       label: "the presiding officer"
#     "dealing-with-a-problem-vote":
#       says: "Dealing with a problem: votes on what happens
#         if the problem continues after the cure period"
#       outcome: "the-general-membership"
#       label: "the General Membership"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
