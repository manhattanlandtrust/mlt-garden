# METADATA
# title: "Proposing an activity"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "proposing-an-activity"
#     title: "Proposing an activity"
#     purpose: "file://./comments.md#purpose"
#     trigger: "A member wants to hold an event, program, project,
#       partnership or private gathering"
#     outcome: "It is approved, or the member knows why not"
#     steps:
#       - id: "write"
#         actor: "The member"
#         action: "writes a proposal, in time"
#         policies:
#           - policy: "a-complete-proposal"
#             otherwise: "Fill in what is missing."
#           - policy: "proposing-in-time"
#             otherwise: "Choose a later date."
#       - id: "present"
#         actor: "The member"
#         action: "presents it at a general member meeting"
#         policies: []
#       - id: "decide"
#         actor: "The Executive Committee"
#         action: "votes on it"
#         policies: [{policy: "approving-a-proposal", otherwise: "Say why."}]
#       - id: "announce"
#         actor: "The organizer"
#         action: "announces it, once approved, and runs it as approved"
#         policies:
#           - policy: "announcing-an-activity"
#             otherwise: "Wait for approval."
package handbook.carver.procedures["proposing-an-activity"]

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
#   Anything new is thought through, heard by the members,
#   and approved before it is announced.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps

# Worked out from it: never read back.

step_responsibilities := {
	"proposing-an-activity-write": {
		"says": "Proposing an activity: writes a proposal, in time",
		"outcome": "the-member",
		"label": "the member",
	},
	"proposing-an-activity-present": {
		"says": "Proposing an activity: presents it at a general member meeting",
		"outcome": "the-member",
		"label": "the member",
	},
	"proposing-an-activity-decide": {
		"says": "Proposing an activity: votes on it",
		"outcome": "executive",
		"label": "the Executive Committee",
		"authority": "executive",
	},
	"proposing-an-activity-announce": {
		"says": "Proposing an activity: announces it, once approved, and runs it as approved",
		"outcome": "the-organizer",
		"label": "the organizer",
	},
}
