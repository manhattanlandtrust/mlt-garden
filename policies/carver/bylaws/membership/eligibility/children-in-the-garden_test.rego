# The examples of Children in the garden, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["children-in-the-garden_test"]

import data.handbook.carver.policies["children-in-the-garden"] as policy
import data.org.fairgarden.operations.policies.children as standard
import rego.v1

# Example: A child planting with a member
# A member is supervising them.
# The answer should be yes.

# METADATA
# title: "A child planting with a member"
# custom:
#   example:
#     id: "planting"
#     title: "A child planting with a member"
#     facts: {"adult-supervising": true}
#     expect: {allow: true}
test_planting if {
	answer := policy.decision with input as {"facts": {"adult-supervising": true}}
	answer.allow == true
}

# Example: A child left alone
# No member is supervising them.
# The answer should be no.

# METADATA
# title: "A child left alone"
# custom:
#   example:
#     id: "alone"
#     title: "A child left alone"
#     facts: {"adult-supervising": false}
#     expect: {allow: false, because: ["supervised"]}
test_alone if {
	answer := policy.decision with input as {"facts": {"adult-supervising": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"supervised"}
}

# What it allows in "A child planting with a member",
# nothing these documents follow refuses outright in the standard it answers.
test_planting_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"adult-supervising": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["children-in-the-garden"].decision`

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
