# The examples of Tending only your own, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["tending-only-your-own_test"]

import data.handbook.carver.policies["tending-only-your-own"] as policy
import data.org.fairgarden.operations.policies["others-resources"] as standard
import rego.v1

# Example: Their own plot
# It is their own plot and its owner did not.
# The answer should be yes.

# METADATA
# title: "Their own plot"
# custom:
#   example:
#     id: "own"
#     title: "Their own plot"
#     facts: {"own-resource": true, "owner-permission": false}
#     expect: {allow: true}
test_own if {
	answer := policy.decision with input as {"facts": {"own-resource": true, "owner-permission": false}}
	answer.allow == true
}

# Example: Watering a friend’s plot, asked to
# It is someone else’s and its owner gave permission.
# The answer should be yes.

# METADATA
# title: "Watering a friend’s plot, asked to"
# custom:
#   example:
#     id: "watering"
#     title: "Watering a friend’s plot, asked to"
#     facts: {"own-resource": false, "owner-permission": true}
#     expect: {allow: true}
test_watering if {
	answer := policy.decision with input as {"facts": {"own-resource": false, "owner-permission": true}}
	answer.allow == true
}

# Example: Picking a neighbor’s peppers
# It is someone else’s and its owner did not.
# The answer should be no.

# METADATA
# title: "Picking a neighbor’s peppers"
# custom:
#   example:
#     id: "neighbor"
#     title: "Picking a neighbor’s peppers"
#     facts: {"own-resource": false, "owner-permission": false}
#     expect: {allow: false, because: ["own"]}
test_neighbor if {
	answer := policy.decision with input as {"facts": {"own-resource": false, "owner-permission": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"own"}
}

# What it allows in "Their own plot", nothing these documents follow refuses
# outright in the standard it answers.
test_own_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"own-resource": true,
			"owner-permission": false,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Watering a friend’s plot, asked to",
# nothing these documents follow refuses outright in the standard it answers.
test_watering_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"own-resource": false,
			"owner-permission": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["tending-only-your-own"].decision`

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
