# The examples of Filling an office for now, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["filling-an-office-for-now_test"]

import data.handbook.serenity.policies["filling-an-office-for-now"] as policy
import data.org.fairgarden.membership.policies["interim-officers"] as standard
import rego.v1

# Example: The only one who offered
# Only one offered and they were not elected.
# The answer should be yes.

# METADATA
# title: "The only one who offered"
# custom:
#   example:
#     id: "only-one"
#     title: "The only one who offered"
#     facts: {contested: false, elected: false}
#     expect: {allow: true}
test_only_one if {
	answer := policy.decision with input as {"facts": {"contested": false, "elected": false}}
	answer.allow == true
}

# Example: Two interested, and won
# More than one is interested in filling it and they won the election for it.
# The answer should be yes.

# METADATA
# title: "Two interested, and won"
# custom:
#   example:
#     id: "won"
#     title: "Two interested, and won"
#     facts: {contested: true, elected: true}
#     expect: {allow: true}
test_won if {
	answer := policy.decision with input as {"facts": {"contested": true, "elected": true}}
	answer.allow == true
}

# Example: Two interested, and no election
# More than one is interested in filling it and they were not elected.
# The answer should be no.

# METADATA
# title: "Two interested, and no election"
# custom:
#   example:
#     id: "unelected"
#     title: "Two interested, and no election"
#     facts: {contested: true, elected: false}
#     expect: {allow: false, because: ["elected"]}
test_unelected if {
	answer := policy.decision with input as {"facts": {"contested": true, "elected": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"elected"}
}

# What it allows in "The only one who offered", nothing these documents follow
# refuses outright in the standard it answers.
test_only_one_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"contested": false,
			"elected": false,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Two interested, and won", nothing these documents follow
# refuses outright in the standard it answers.
test_won_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"contested": true,
			"elected": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["filling-an-office-for-now"].decision`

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
