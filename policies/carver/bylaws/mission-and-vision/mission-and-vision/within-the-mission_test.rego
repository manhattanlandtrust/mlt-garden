# The examples of Within the garden’s mission, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["within-the-mission_test"]

import data.handbook.carver.policies["within-the-mission"] as policy
import data.org.fairgarden.procedure.policies.mission as standard
import rego.v1

# Example: Harvesting tomatoes from a plot
# What it is for is growing and harvesting organic produce.
# The answer should be yes.

# METADATA
# title: "Harvesting tomatoes from a plot"
# custom:
#   example:
#     id: "harvest"
#     title: "Harvesting tomatoes from a plot"
#     facts: {purpose: "produce"}
#     expect: {allow: true}
test_harvest if {
	answer := policy.decision with input as {"facts": {"purpose": "produce"}}
	answer.allow == true
}

# Example: A composting workshop for the block
# What it is for is an educational or recreational event.
# The answer should be yes.

# METADATA
# title: "A composting workshop for the block"
# custom:
#   example:
#     id: "workshop"
#     title: "A composting workshop for the block"
#     facts: {purpose: "events"}
#     expect: {allow: true}
test_workshop if {
	answer := policy.decision with input as {"facts": {"purpose": "events"}}
	answer.allow == true
}

# Example: A private sale for one member
# What it is for is something else.
# The answer should be no.

# METADATA
# title: "A private sale for one member"
# custom:
#   example:
#     id: "private"
#     title: "A private sale for one member"
#     facts: {purpose: "other"}
#     expect: {allow: false, because: ["serving-east-harlem"]}
test_private if {
	answer := policy.decision with input as {"facts": {"purpose": "other"}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"serving-east-harlem"}
}

# What it allows in "Harvesting tomatoes from a plot",
# nothing these documents follow refuses outright in the standard it answers.
test_harvest_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"purpose": "produce",
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A composting workshop for the block",
# nothing these documents follow refuses outright in the standard it answers.
test_workshop_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"purpose": "events"}, "tenant": "carver"}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["within-the-mission"].decision`

# Whether an answer beneath this one, of an organization these documents follow,
# refuses outright: for what it was told, and not for what it was not.
refused_beneath(answer) if {
	some mine in answer.by
	mine.by == own
	some other in answer.by
	other.layer < mine.layer
	other.decision.allow == false
	not lacking(other)
}

# Whether an answer wants facts it was not told.
lacking(other) if count(other.decision.missing) > 0
