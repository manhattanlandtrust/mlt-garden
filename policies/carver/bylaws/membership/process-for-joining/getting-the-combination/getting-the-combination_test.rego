# The examples of Getting the lock combination, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["getting-the-combination_test"]

import data.handbook.carver.policies["getting-the-combination"] as policy
import data.org.fairgarden.operations.policies["key-holding"] as standard
import rego.v1

# Example: A new member, every step done
# They completed every membership requirement and their membership fees
# were received.
# The answer should be yes.

# METADATA
# title: "A new member, every step done"
# custom:
#   example:
#     id: "member"
#     title: "A new member, every step done"
#     facts: {"requirements-completed": true, "fee-paid": true}
#     expect: {allow: true}
test_member if {
	answer := policy.decision with input as {"facts": {"requirements-completed": true, "fee-paid": true}}
	answer.allow == true
}

# Example: No volunteer hours yet
# They have not and their membership fees were received.
# The answer should be no.

# METADATA
# title: "No volunteer hours yet"
# custom:
#   example:
#     id: "halfway"
#     title: "No volunteer hours yet"
#     facts: {"requirements-completed": false, "fee-paid": true}
#     expect: {allow: false, because: ["requirements"]}
test_halfway if {
	answer := policy.decision with input as {"facts": {"requirements-completed": false, "fee-paid": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"requirements"}
}

# What it allows in "A new member, every step done",
# nothing these documents follow refuses outright in the standard it answers.
test_member_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"requirements-completed": true,
			"fee-paid": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["getting-the-combination"].decision`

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
