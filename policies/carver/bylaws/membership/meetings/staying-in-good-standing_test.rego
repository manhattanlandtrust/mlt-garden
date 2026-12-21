# The examples of Staying in good standing, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["staying-in-good-standing_test"]

import data.handbook.carver.policies["staying-in-good-standing"] as policy
import data.org.fairgarden.membership.policies["good-standing"] as standard
import rego.v1

# Example: At five meetings
# The meetings they attended is 5 and the meetings in a row they have missed
# is 0.
# The answer should be yes.

# METADATA
# title: "At five meetings"
# custom:
#   example:
#     id: "regular"
#     title: "At five meetings"
#     facts: {"meetings-attended": 5, "meetings-missed-in-a-row": 0}
#     expect: {allow: true}
test_regular if {
	answer := policy.decision with input as {"facts": {"meetings-attended": 5, "meetings-missed-in-a-row": 0}}
	answer.allow == true
}

# Example: Missed four in a row
# The meetings they attended is 5 and the meetings in a row they have missed
# is 4.
# The answer should be no.

# METADATA
# title: "Missed four in a row"
# custom:
#   example:
#     id: "away"
#     title: "Missed four in a row"
#     facts: {"meetings-attended": 5, "meetings-missed-in-a-row": 4}
#     expect: {allow: false, because: ["meetings"]}
test_away if {
	answer := policy.decision with input as {"facts": {"meetings-attended": 5, "meetings-missed-in-a-row": 4}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"meetings"}
}

# Example: At two meetings
# The meetings they attended is 2 and the meetings in a row they have missed
# is 0.
# The answer should be no.

# METADATA
# title: "At two meetings"
# custom:
#   example:
#     id: "twice"
#     title: "At two meetings"
#     facts: {"meetings-attended": 2, "meetings-missed-in-a-row": 0}
#     expect: {allow: false, because: ["meetings"]}
test_twice if {
	answer := policy.decision with input as {"facts": {"meetings-attended": 2, "meetings-missed-in-a-row": 0}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"meetings"}
}

# What it allows in "At five meetings", nothing these documents follow refuses
# outright in the standard it answers.
test_regular_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"meetings-attended": 5,
			"meetings-missed-in-a-row": 0,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["staying-in-good-standing"].decision`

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
