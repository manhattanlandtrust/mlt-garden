# The examples of Gardening organically, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["gardening-organically_test"]

import data.handbook.carver.policies["gardening-organically"] as policy
import data.org.fairgarden.operations.policies.organic as standard
import rego.v1

# Example: Compost and nothing else
# They use none.
# The answer should be yes.

# METADATA
# title: "Compost and nothing else"
# custom:
#   example:
#     id: "compost"
#     title: "Compost and nothing else"
#     facts: {"chemicals-used": false}
#     expect: {allow: true}
test_compost if {
	answer := policy.decision with input as {"facts": {"chemicals-used": false}}
	answer.allow == true
}

# Example: Miracle-Gro on the tomatoes
# They use herbicides, chemical fertilizer, human waste or pesticides.
# The answer should be no.

# METADATA
# title: "Miracle-Gro on the tomatoes"
# custom:
#   example:
#     id: "miracle-gro"
#     title: "Miracle-Gro on the tomatoes"
#     facts: {"chemicals-used": true}
#     expect: {allow: false, because: ["organic"]}
test_miracle_gro if {
	answer := policy.decision with input as {"facts": {"chemicals-used": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"organic"}
}

# What it allows in "Compost and nothing else", nothing these documents follow
# refuses outright in the standard it answers.
test_compost_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"chemicals-used": false,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["gardening-organically"].decision`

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
