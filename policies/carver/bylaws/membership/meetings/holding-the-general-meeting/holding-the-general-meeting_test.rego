# The examples of Holding the general meeting, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["holding-the-general-meeting_test"]

import data.handbook.carver.policies["holding-the-general-meeting"] as policy
import data.org.fairgarden.meetings.policies["regular-meetings"] as standard
import rego.v1

# Example: The last Saturday in May
# It is February through November, it is on the last Saturday, 9 to 10 a.m.,
# and it is not.
# The answer should be yes.

# METADATA
# title: "The last Saturday in May"
# custom:
#   example:
#     id: "may"
#     title: "The last Saturday in May"
#     facts:
#       "in-season": true
#       "on-the-set-day": true
#       "on-the-fallback-day": false
#     expect: {allow: true}
test_may if {
	answer := policy.decision with input as {"facts": {
		"in-season": true,
		"on-the-set-day": true,
		"on-the-fallback-day": false,
	}}
	answer.allow == true
}

# Example: A meeting in January
# It is December or January, it is on the last Saturday, 9 to 10 a.m.,
# and it is not.
# The answer should be no, because of (a).

# METADATA
# title: "A meeting in January"
# custom:
#   example:
#     id: "january"
#     title: "A meeting in January"
#     facts:
#       "in-season": false
#       "on-the-set-day": true
#       "on-the-fallback-day": false
#     expect: {allow: false, because: ["season"]}
test_january if {
	answer := policy.decision with input as {"facts": {
		"in-season": false,
		"on-the-set-day": true,
		"on-the-fallback-day": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"season"}
}

# Example: Moved a week for a holiday
# It is February through November, it is not, and it is the following Saturday,
# the last one a holiday.
# The answer should be yes.

# METADATA
# title: "Moved a week for a holiday"
# custom:
#   example:
#     id: "holiday"
#     title: "Moved a week for a holiday"
#     facts:
#       "in-season": true
#       "on-the-set-day": false
#       "on-the-fallback-day": true
#     expect: {allow: true}
test_holiday if {
	answer := policy.decision with input as {"facts": {
		"in-season": true,
		"on-the-set-day": false,
		"on-the-fallback-day": true,
	}}
	answer.allow == true
}

# Example: Called for a Sunday
# It is February through November, it is not, and it is not.
# The answer should be no, because of (b).

# METADATA
# title: "Called for a Sunday"
# custom:
#   example:
#     id: "sunday"
#     title: "Called for a Sunday"
#     facts:
#       "in-season": true
#       "on-the-set-day": false
#       "on-the-fallback-day": false
#     expect: {allow: false, because: ["day"]}
test_sunday if {
	answer := policy.decision with input as {"facts": {
		"in-season": true,
		"on-the-set-day": false,
		"on-the-fallback-day": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"day"}
}

# What it allows in "The last Saturday in May", nothing these documents follow
# refuses outright in the standard it answers.
test_may_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"in-season": true,
			"on-the-set-day": true,
			"on-the-fallback-day": false,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Moved a week for a holiday",
# nothing these documents follow refuses outright in the standard it answers.
test_holiday_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"in-season": true,
			"on-the-set-day": false,
			"on-the-fallback-day": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["holding-the-general-meeting"].decision`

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
