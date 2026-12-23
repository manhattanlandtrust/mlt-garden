# The examples of Who may vote, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook.carver.tests["who-may-vote_test"]

import data.handbook.carver.policies["who-may-vote"] as policy
import data.org.fairgarden.membership.policies.voting as standard
import rego.v1

# Example: A Full Member in good standing
# They completed every joining requirement and they are in good standing.
# The answer should be yes.

# METADATA
# title: "A Full Member in good standing"
# custom:
#   example:
#     id: "full"
#     title: "A Full Member in good standing"
#     facts: {"voting-member": true, "in-good-standing": true}
#     expect: {allow: true}
test_full if {
	answer := policy.decision with input as {"facts": {"voting-member": true, "in-good-standing": true}}
	answer.allow == true
}

# Example: A New Member
# They are still a New Member and they are in good standing.
# The answer should be no.

# METADATA
# title: "A New Member"
# custom:
#   example:
#     id: "new"
#     title: "A New Member"
#     facts: {"voting-member": false, "in-good-standing": true}
#     expect: {allow: false, because: ["full"]}
test_new if {
	answer := policy.decision with input as {"facts": {"voting-member": false, "in-good-standing": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"full"}
}

# What it allows in "A Full Member in good standing",
# nothing these documents follow refuses outright in the standard it answers.
test_full_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"voting-member": true,
			"in-good-standing": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["who-may-vote"].decision`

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
