# The examples of Guests in the garden, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["guests-in-the-garden_test"]

import data.handbook.carver.policies["guests-in-the-garden"] as policy
import data.org.fairgarden.operations.policies.guests as standard
import rego.v1

# Example: A member’s friend, with them
# A member is with them.
# The answer should be yes.

# METADATA
# title: "A member’s friend, with them"
# custom:
#   example:
#     id: "friend"
#     title: "A member’s friend, with them"
#     facts: {"accompanied-by-member": true}
#     expect: {allow: true}
test_friend if {
	answer := policy.decision with input as {"facts": {"accompanied-by-member": true}}
	answer.allow == true
}

# Example: A visitor alone
# No member is with them.
# The answer should be no.

# METADATA
# title: "A visitor alone"
# custom:
#   example:
#     id: "alone"
#     title: "A visitor alone"
#     facts: {"accompanied-by-member": false}
#     expect: {allow: false, because: ["accompanied"]}
test_alone if {
	answer := policy.decision with input as {"facts": {"accompanied-by-member": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"accompanied"}
}

# What it allows in "A member’s friend, with them",
# nothing these documents follow refuses outright in the standard it answers.
test_friend_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"accompanied-by-member": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["guests-in-the-garden"].decision`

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
