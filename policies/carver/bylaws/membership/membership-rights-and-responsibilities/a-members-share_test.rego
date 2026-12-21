# The examples of A member’s share, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["a-members-share_test"]

import data.handbook.carver.policies["a-members-share"] as policy
import data.org.fairgarden.membership.policies.contribution as standard
import rego.v1

# Example: Every hour, workday and event
# The volunteer hours they have logged this season is 24 hours,
# the hours they have kept the garden open this year is 24 hours,
# the Official Workdays they attended is 2, and they led an event or a Workday.
# The answer should be yes.

# METADATA
# title: "Every hour, workday and event"
# custom:
#   example:
#     id: "full-season"
#     title: "Every hour, workday and event"
#     facts:
#       "work-hours": 24
#       "scheduled-hours": 24
#       "workdays-attended": 2
#       "led-an-event": true
#     expect: {allow: true}
test_full_season if {
	answer := policy.decision with input as {"facts": {
		"work-hours": 24,
		"scheduled-hours": 24,
		"workdays-attended": 2,
		"led-an-event": true,
	}}
	answer.allow == true
}

# Example: Ten hours logged
# The volunteer hours they have logged this season is 10 hours,
# the hours they have kept the garden open this year is 24 hours,
# the Official Workdays they attended is 2, and they led an event or a Workday.
# The answer should be no, because of (a).

# METADATA
# title: "Ten hours logged"
# custom:
#   example:
#     id: "ten"
#     title: "Ten hours logged"
#     facts:
#       "work-hours": 10
#       "scheduled-hours": 24
#       "workdays-attended": 2
#       "led-an-event": true
#     expect: {allow: false, because: ["hours"]}
test_ten if {
	answer := policy.decision with input as {"facts": {
		"work-hours": 10,
		"scheduled-hours": 24,
		"workdays-attended": 2,
		"led-an-event": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"hours"}
}

# Example: Never opened the garden
# The volunteer hours they have logged this season is 24 hours,
# the hours they have kept the garden open this year is 0 hours,
# the Official Workdays they attended is 2, and they led an event or a Workday.
# The answer should be no, because of (b).

# METADATA
# title: "Never opened the garden"
# custom:
#   example:
#     id: "never-open"
#     title: "Never opened the garden"
#     facts:
#       "work-hours": 24
#       "scheduled-hours": 0
#       "workdays-attended": 2
#       "led-an-event": true
#     expect: {allow: false, because: ["open"]}
test_never_open if {
	answer := policy.decision with input as {"facts": {
		"work-hours": 24,
		"scheduled-hours": 0,
		"workdays-attended": 2,
		"led-an-event": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"open"}
}

# Example: At one Workday
# The volunteer hours they have logged this season is 24 hours,
# the hours they have kept the garden open this year is 24 hours,
# the Official Workdays they attended is 1, and they led an event or a Workday.
# The answer should be no, because of (c).

# METADATA
# title: "At one Workday"
# custom:
#   example:
#     id: "one-workday"
#     title: "At one Workday"
#     facts:
#       "work-hours": 24
#       "scheduled-hours": 24
#       "workdays-attended": 1
#       "led-an-event": true
#     expect: {allow: false, because: ["workdays"]}
test_one_workday if {
	answer := policy.decision with input as {"facts": {
		"work-hours": 24,
		"scheduled-hours": 24,
		"workdays-attended": 1,
		"led-an-event": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"workdays"}
}

# What it allows in "Every hour, workday and event",
# nothing these documents follow refuses outright in the standard it answers.
test_full_season_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"work-hours": 24,
			"scheduled-hours": 24,
			"workdays-attended": 2,
			"led-an-event": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["a-members-share"].decision`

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
