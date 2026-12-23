# The examples of A quorum, as tests: opa test shows whether the rules give the
# answers the organization says they should.
package handbook.serenity.tests["a-quorum-of-the-members_test"]

import data.handbook.serenity.policies["a-quorum-of-the-members"] as policy
import data.org.fairgarden.meetings.policies.quorum as standard
import rego.v1

# Example: Ten of fifteen members there
# The number of members present is 10 (66.7%) and the number of members is 15.
# The answer should be yes.

# METADATA
# title: "Ten of fifteen members there"
# custom:
#   example:
#     id: "ten-of-fifteen"
#     title: "Ten of fifteen members there"
#     facts: {"members-present": 10, "voting-members": 15}
#     expect: {allow: true}
test_ten_of_fifteen if {
	answer := policy.decision with input as {"facts": {"members-present": 10, "voting-members": 15}}
	answer.allow == true
}

# Example: Half the members there
# The number of members present is 7 (46.7%) and the number of members is 15.
# The answer should be no.

# METADATA
# title: "Half the members there"
# custom:
#   example:
#     id: "half"
#     title: "Half the members there"
#     facts: {"members-present": 7, "voting-members": 15}
#     expect: {allow: false, because: ["two-thirds"]}
test_half if {
	answer := policy.decision with input as {"facts": {"members-present": 7, "voting-members": 15}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"two-thirds"}
}

# What it allows in "Ten of fifteen members there",
# nothing these documents follow refuses outright in the standard it answers.
test_ten_of_fifteen_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"members-present": 10,
			"voting-members": 15,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["a-quorum-of-the-members"].decision`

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
