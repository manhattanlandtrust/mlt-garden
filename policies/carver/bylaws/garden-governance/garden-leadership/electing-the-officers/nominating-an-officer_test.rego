# The examples of Nominating an officer, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["nominating-an-officer_test"]

import data.handbook.carver.policies["nominating-an-officer"] as policy
import data.org.fairgarden.meetings.policies.nominations as standard
import rego.v1

# Example: A member nominating themselves
# The nominee is a member in good standing and a member in good standing
# nominated them.
# The answer should be yes.

# METADATA
# title: "A member nominating themselves"
# custom:
#   example:
#     id: "self"
#     title: "A member nominating themselves"
#     facts: {"candidate-may-serve": true, nominated: true}
#     expect: {allow: true}
test_self if {
	answer := policy.decision with input as {"facts": {"candidate-may-serve": true, "nominated": true}}
	answer.allow == true
}

# Example: A lapsed member nominated
# The nominee is not and a member in good standing nominated them.
# The answer should be no.

# METADATA
# title: "A lapsed member nominated"
# custom:
#   example:
#     id: "lapsed"
#     title: "A lapsed member nominated"
#     facts: {"candidate-may-serve": false, nominated: true}
#     expect: {allow: false, because: ["standing"]}
test_lapsed if {
	answer := policy.decision with input as {"facts": {"candidate-may-serve": false, "nominated": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"standing"}
}

# What it allows in "A member nominating themselves",
# nothing these documents follow refuses outright in the standard it answers.
test_self_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"candidate-may-serve": true,
			"nominated": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["nominating-an-officer"].decision`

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
