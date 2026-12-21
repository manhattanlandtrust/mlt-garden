# The examples of Signing a check, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.serenity.tests["signing-a-check_test"]

import data.handbook.serenity.policies["signing-a-check"] as policy
import data.org.fairgarden.finances.policies["check-signing"] as standard
import rego.v1

# Example: The treasurer and two officers
# The number of officers who signed is 3.
# The answer should be yes.

# METADATA
# title: "The treasurer and two officers"
# custom:
#   example:
#     id: "three"
#     title: "The treasurer and two officers"
#     facts: {"authorized-signatures": 3}
#     expect: {allow: true}
test_three if {
	answer := policy.decision with input as {"facts": {"authorized-signatures": 3}}
	answer.allow == true
}

# Example: The treasurer alone
# The number of officers who signed is 1.
# The answer should be no.

# METADATA
# title: "The treasurer alone"
# custom:
#   example:
#     id: "one"
#     title: "The treasurer alone"
#     facts: {"authorized-signatures": 1}
#     expect: {allow: false, because: ["signed"]}
test_one if {
	answer := policy.decision with input as {"facts": {"authorized-signatures": 1}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"signed"}
}

# What it allows in "The treasurer and two officers",
# nothing these documents follow refuses outright in the standard it answers.
test_three_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"authorized-signatures": 3,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["signing-a-check"].decision`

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
