# The examples of Holding the general meeting, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["holding-the-general-meeting_test"]

import data.handbook.serenity.policies["holding-the-general-meeting"] as policy
import data.org.fairgarden.meetings.policies["regular-meetings"] as standard
import rego.v1

# Example: The first Tuesday in June
# It is the garden season and it is on the first Tuesday of the month.
# The answer should be yes.

# METADATA
# title: "The first Tuesday in June"
# custom:
#   example:
#     id: "june"
#     title: "The first Tuesday in June"
#     facts: {"in-season": true, "on-the-set-day": true}
#     expect: {allow: true}
test_june if {
	answer := policy.decision with input as {"facts": {"in-season": true, "on-the-set-day": true}}
	answer.allow == true
}

# Example: A meeting in January
# It is the off-season and it is on the first Tuesday of the month.
# The answer should be no, because of (a).

# METADATA
# title: "A meeting in January"
# custom:
#   example:
#     id: "winter"
#     title: "A meeting in January"
#     facts: {"in-season": false, "on-the-set-day": true}
#     expect: {allow: false, because: ["season"]}
test_winter if {
	answer := policy.decision with input as {"facts": {"in-season": false, "on-the-set-day": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"season"}
}

# Example: Called for a Thursday
# It is the garden season and it is on another day.
# The answer should be no, because of (b).

# METADATA
# title: "Called for a Thursday"
# custom:
#   example:
#     id: "thursday"
#     title: "Called for a Thursday"
#     facts: {"in-season": true, "on-the-set-day": false}
#     expect: {allow: false, because: ["tuesday"]}
test_thursday if {
	answer := policy.decision with input as {"facts": {"in-season": true, "on-the-set-day": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"tuesday"}
}

# What it allows in "The first Tuesday in June", nothing these documents follow
# refuses outright in the standard it answers.
test_june_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"in-season": true,
			"on-the-set-day": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["holding-the-general-meeting"].decision`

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
