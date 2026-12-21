# The examples of Using the compost shed, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["using-the-compost-shed_test"]

import data.handbook.carver.policies["using-the-compost-shed"] as policy
import data.org.fairgarden.operations.policies.compost as standard
import rego.v1

# Example: A trained member
# They completed Compost Training.
# The answer should be yes.

# METADATA
# title: "A trained member"
# custom:
#   example:
#     id: "trained"
#     title: "A trained member"
#     facts: {"compost-trained": true}
#     expect: {allow: true}
test_trained if {
	answer := policy.decision with input as {"facts": {"compost-trained": true}}
	answer.allow == true
}

# Example: A member never trained
# They have not.
# The answer should be no.

# METADATA
# title: "A member never trained"
# custom:
#   example:
#     id: "untrained"
#     title: "A member never trained"
#     facts: {"compost-trained": false}
#     expect: {allow: false, because: ["trained"]}
test_untrained if {
	answer := policy.decision with input as {"facts": {"compost-trained": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"trained"}
}

# What it allows in "A trained member", nothing these documents follow refuses
# outright in the standard it answers.
test_trained_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"compost-trained": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["using-the-compost-shed"].decision`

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
