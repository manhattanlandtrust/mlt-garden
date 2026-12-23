# METADATA
# title: "Applying to join"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "applying-to-join"
#     title: "Applying to join"
#     purpose: "file://./comments.md#purpose"
#     trigger: "Someone wants to get involved in the garden"
#     outcome: "They are accepted as a member or a volunteer, or know why not"
#     steps:
#       - id: "contact"
#         actor: "The person interested"
#         action: "calls the garden’s contact number,
#           on the posted open hours sign, or talks to a member"
#         policies: []
#       - id: "apply"
#         actor: "The person interested"
#         action: "fills out a membership application form,
#           which the Executive Committee reviews"
#         policies: [{policy: "membership-application"}]
#       - id: "accept"
#         actor: "The garden membership"
#         action: "passes a motion to accept them as a participant"
#         policies:
#           - policy: "becoming-a-participant"
#             otherwise: "Tell them what is still to do."
#       - id: "meet"
#         actor: "The Executive Committee"
#         action: "meets them to answer questions and go over the by-laws,
#           in particular the membership requirements"
#         policies: []
#       - id: "vote"
#         actor: "The General Membership"
#         action: "votes to accept or reject them,
#           at the next scheduled meeting after their probation"
#         policies:
#           - {policy: "finishing-probation", otherwise: "Tell them why."}
package handbook.serenity.procedures["applying-to-join"]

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
#   Whoever wants to join knows how, and the garden knows them before they
#   become a member.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "applying-to-join-contact":
#       says: "Applying to join: calls the garden’s contact number,
#         on the posted open hours sign, or talks to a member"
#       outcome: "the-person-interested"
#       label: "the person interested"
#     "applying-to-join-apply":
#       says: "Applying to join: fills out a membership application form,
#         which the Executive Committee reviews"
#       outcome: "the-person-interested"
#       label: "the person interested"
#     "applying-to-join-accept":
#       says: "Applying to join: passes a motion to accept them as
#         a participant"
#       outcome: "the-garden-membership"
#       label: "the garden membership"
#     "applying-to-join-meet":
#       says: "Applying to join: meets them to answer questions
#         and go over the by-laws, in particular the membership requirements"
#       outcome: "executive"
#       label: "the Executive Committee"
#       authority: "executive"
#     "applying-to-join-vote":
#       says: "Applying to join: votes to accept or reject them,
#         at the next scheduled meeting after their probation"
#       outcome: "the-general-membership"
#       label: "the General Membership"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
