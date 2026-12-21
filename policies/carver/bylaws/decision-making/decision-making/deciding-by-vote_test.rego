# The examples of Deciding by vote, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["deciding-by-vote_test"]

import data.handbook.carver.policies["deciding-by-vote"] as policy
import data.org.fairgarden.meetings.policies.deciding as standard
import rego.v1

# Example: Eight for, four against
# The number of votes for it is 8 and the number of votes against it is 4.
# The answer should be yes.

# METADATA
# title: "Eight for, four against"
# custom:
#   example:
#     id: "eight-of-twelve"
#     title: "Eight for, four against"
#     facts: {"votes-for": 8, "votes-against": 4}
#     expect: {allow: true}
test_eight_of_twelve if {
	answer := policy.decision with input as {"facts": {"votes-for": 8, "votes-against": 4}}
	answer.allow == true
}

# Example: Six for and six against
# The number of votes for it is 6 and the number of votes against it is 6.
# The answer should be no.

# METADATA
# title: "Six for and six against"
# custom:
#   example:
#     id: "tied"
#     title: "Six for and six against"
#     facts: {"votes-for": 6, "votes-against": 6}
#     expect: {allow: false, because: ["majority"]}
test_tied if {
	answer := policy.decision with input as {"facts": {"votes-for": 6, "votes-against": 6}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"majority"}
}

# What it allows in "Eight for, four against", nothing these documents follow
# refuses outright in the standard it answers.
test_eight_of_twelve_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"votes-for": 8,
			"votes-against": 4,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["deciding-by-vote"].decision`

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
