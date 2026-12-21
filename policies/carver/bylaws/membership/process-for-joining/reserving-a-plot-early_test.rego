# The examples of Reserving a plot early, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["reserving-a-plot-early_test"]

import data.handbook.carver.policies["reserving-a-plot-early"] as policy
import data.org.fairgarden.operations.policies["early-reservation"] as standard
import rego.v1

# Example: Three weeks to the next meeting
# Only the volunteer hours or a meeting is left, the time until the next workday
# or meeting is 20 days, and the Executive Committee agreed.
# The answer should be yes.

# METADATA
# title: "Three weeks to the next meeting"
# custom:
#   example:
#     id: "three-weeks"
#     title: "Three weeks to the next meeting"
#     facts:
#       "only-hours-or-meeting-left": true
#       "days-to-next-chance": 20
#       "executive-agreed": true
#     expect: {allow: true}
test_three_weeks if {
	answer := policy.decision with input as {"facts": {
		"only-hours-or-meeting-left": true,
		"days-to-next-chance": 20,
		"executive-agreed": true,
	}}
	answer.allow == true
}

# Example: The meeting is next week
# Only the volunteer hours or a meeting is left, the time until the next workday
# or meeting is 7 days, and the Executive Committee agreed.
# The answer should be no.

# METADATA
# title: "The meeting is next week"
# custom:
#   example:
#     id: "soon"
#     title: "The meeting is next week"
#     facts:
#       "only-hours-or-meeting-left": true
#       "days-to-next-chance": 7
#       "executive-agreed": true
#     expect: {allow: false, because: ["waiting"]}
test_soon if {
	answer := policy.decision with input as {"facts": {
		"only-hours-or-meeting-left": true,
		"days-to-next-chance": 7,
		"executive-agreed": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"waiting"}
}

# What it allows in "Three weeks to the next meeting",
# nothing these documents follow refuses outright in the standard it answers.
test_three_weeks_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"only-hours-or-meeting-left": true,
			"days-to-next-chance": 20,
			"executive-agreed": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["reserving-a-plot-early"].decision`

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
