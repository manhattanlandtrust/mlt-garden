# METADATA
# title: "Holding a clean up"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "holding-a-cleanup"
#     title: "Holding a clean up"
#     purpose: "file://./comments.md#purpose"
#     trigger: "A Saturday in the season, or whenever the garden needs it"
#     outcome: "The garden and the sidewalk are clean,
#       and the members have met informally"
#     steps:
#       - id: "time"
#         actor: "The Garden Membership"
#         action: "decides the time of the clean up"
#         policies: []
#       - id: "clean"
#         actor: "The members"
#         action: "clear the garden of trash and debris,
#           and look after the sidewalk outside it"
#         policies: []
#       - id: "meet"
#         actor: "The members"
#         action: "hold an informal meeting while they are there, as needed"
#         policies: []
#     carriesOut: {policy: "keeping-up-the-garden", term: "cleanup"}
package handbook.serenity.procedures["holding-a-cleanup"]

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
#   The garden and the sidewalk in front of it are kept up, together,
#   through the season.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps
carries_out := record.carriesOut

# Worked out from it: never read back.

step_responsibilities := {
	"holding-a-cleanup-time": {
		"says": "Holding a clean up: decides the time of the clean up",
		"outcome": "the-garden-membership-2",
		"label": "the Garden Membership",
	},
	"holding-a-cleanup-clean": {
		"says": "Holding a clean up: clear the garden of trash and debris, and look after the sidewalk outside it",
		"outcome": "membership",
		"label": "the members",
		"authority": "membership",
	},
	"holding-a-cleanup-meet": {
		"says": "Holding a clean up: hold an informal meeting while they are there, as needed",
		"outcome": "membership",
		"label": "the members",
		"authority": "membership",
	},
}
