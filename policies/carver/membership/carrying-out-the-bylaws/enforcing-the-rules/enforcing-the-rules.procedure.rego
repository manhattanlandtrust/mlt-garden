# METADATA
# title: "Enforcing the rules"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "enforcing-the-rules"
#     title: "Enforcing the rules"
#     purpose: "file://./comments.md#purpose"
#     trigger: "A member breaks a rule"
#     outcome: "The issue is corrected, or the membership has decided"
#     steps:
#       - id: "how-serious"
#         actor: "Garden Leadership"
#         action: "sees how serious it is"
#         policies: [{policy: "how-serious-it-is"}]
#       - id: "next"
#         actor: "Garden Leadership"
#         action: "takes the next step, bringing a suspension
#           or revocation to a membership vote"
#         policies: [{policy: "the-next-step"}]
#       - id: "emergency"
#         actor: "The Executive Committee"
#         action: "suspends their access at once, where it is a real risk"
#         policies:
#           - policy: "an-emergency-suspension"
#             otherwise: "Wait for the membership."
package handbook.carver.procedures["enforcing-the-rules"]

import rego.v1

# The procedure, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.procedure
}

id := record.id
title := record.title

# METADATA
# description: "A violation is corrected as gently as it can be."
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps

# Worked out from it: never read back.

step_responsibilities := {
	"enforcing-the-rules-how-serious": {
		"says": "Enforcing the rules: sees how serious it is",
		"outcome": "garden-leadership",
		"label": "garden Leadership",
	},
	"enforcing-the-rules-next": {
		"says": "Enforcing the rules: takes the next step, bringing a suspension or revocation to a membership vote",
		"outcome": "garden-leadership",
		"label": "garden Leadership",
	},
	"enforcing-the-rules-emergency": {
		"says": "Enforcing the rules: suspends their access at once, where it is a real risk",
		"outcome": "executive",
		"label": "the Executive Committee",
		"authority": "executive",
	},
}
