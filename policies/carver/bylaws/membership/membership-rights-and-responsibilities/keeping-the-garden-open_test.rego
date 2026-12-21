# The examples of Keeping the garden open, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["keeping-the-garden-open_test"]

import data.handbook.carver.policies["keeping-the-garden-open"] as policy
import data.org.fairgarden.operations.policies["public-hours"] as standard
import rego.v1

# Example: Twenty hours, ten posted, five on the weekend
# The hours a week it is open is 20 hours, the hours a week posted is 10 hours,
# and the posted hours on a weekend is 5 hours.
# The answer should be yes.

# METADATA
# title: "Twenty hours, ten posted, five on the weekend"
# custom:
#   example:
#     id: "full"
#     title: "Twenty hours, ten posted, five on the weekend"
#     facts:
#       "weekly-open-hours": 20
#       "posted-hours": 10
#       "weekend-posted-hours": 5
#     expect: {allow: true}
test_full if {
	answer := policy.decision with input as {"facts": {
		"weekly-open-hours": 20,
		"posted-hours": 10,
		"weekend-posted-hours": 5,
	}}
	answer.allow == true
}

# Example: Open twelve hours a week
# The hours a week it is open is 12 hours, the hours a week posted is 10 hours,
# and the posted hours on a weekend is 5 hours.
# The answer should be no, because of (a).

# METADATA
# title: "Open twelve hours a week"
# custom:
#   example:
#     id: "twelve"
#     title: "Open twelve hours a week"
#     facts:
#       "weekly-open-hours": 12
#       "posted-hours": 10
#       "weekend-posted-hours": 5
#     expect: {allow: false, because: ["twenty"]}
test_twelve if {
	answer := policy.decision with input as {"facts": {
		"weekly-open-hours": 12,
		"posted-hours": 10,
		"weekend-posted-hours": 5,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"twenty"}
}

# Example: No posted weekend hours
# The hours a week it is open is 20 hours, the hours a week posted is 10 hours,
# and the posted hours on a weekend is 0 hours.
# The answer should be no, because of (b).

# METADATA
# title: "No posted weekend hours"
# custom:
#   example:
#     id: "weekdays"
#     title: "No posted weekend hours"
#     facts:
#       "weekly-open-hours": 20
#       "posted-hours": 10
#       "weekend-posted-hours": 0
#     expect: {allow: false, because: ["posted"]}
test_weekdays if {
	answer := policy.decision with input as {"facts": {
		"weekly-open-hours": 20,
		"posted-hours": 10,
		"weekend-posted-hours": 0,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"posted"}
}

# What it allows in "Twenty hours, ten posted, five on the weekend",
# nothing these documents follow refuses outright in the standard it answers.
test_full_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"weekly-open-hours": 20,
			"posted-hours": 10,
			"weekend-posted-hours": 5,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["keeping-the-garden-open"].decision`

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
