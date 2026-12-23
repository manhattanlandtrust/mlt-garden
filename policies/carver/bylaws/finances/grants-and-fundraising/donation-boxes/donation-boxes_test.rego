# The examples of Donation boxes, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["donation-boxes_test"]

import data.handbook.carver.policies["donation-boxes"] as policy
import data.org.fairgarden.donations.policies["donation-boxes"] as standard
import rego.v1

# Example: A portable box at the fair, approved and watched
# It is labeled for MLT, for the garden, it is kept locked,
# its keys with authorized officers, it is a portable box, at an event,
# the Treasurer approved it first, and someone supervises it at all times.
# The answer should be yes.

# METADATA
# title: "A portable box at the fair, approved and watched"
# custom:
#   example:
#     id: "event-box"
#     title: "A portable box at the fair, approved and watched"
#     facts:
#       labeled: true
#       lockable: true
#       portable: true
#       "box-approved": true
#       supervised: true
#     expect: {allow: true}
test_event_box if {
	answer := policy.decision with input as {"facts": {
		"labeled": true,
		"lockable": true,
		"portable": true,
		"box-approved": true,
		"supervised": true,
	}}
	answer.allow == true
}

# Example: An open jar
# It is labeled for MLT, for the garden, it is not, it is a portable box,
# at an event, the Treasurer approved it first, and someone supervises it at
# all times.
# The answer should be no, because of (a).

# METADATA
# title: "An open jar"
# custom:
#   example:
#     id: "jar"
#     title: "An open jar"
#     facts:
#       labeled: true
#       lockable: false
#       portable: true
#       "box-approved": true
#       supervised: true
#     expect: {allow: false, because: ["labeled"]}
test_jar if {
	answer := policy.decision with input as {"facts": {
		"labeled": true,
		"lockable": false,
		"portable": true,
		"box-approved": true,
		"supervised": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"labeled"}
}

# Example: Left alone on a table
# It is labeled for MLT, for the garden, it is kept locked,
# its keys with authorized officers, it is a portable box, at an event,
# the Treasurer approved it first, and it is left alone.
# The answer should be no, because of (b).

# METADATA
# title: "Left alone on a table"
# custom:
#   example:
#     id: "alone"
#     title: "Left alone on a table"
#     facts:
#       labeled: true
#       lockable: true
#       portable: true
#       "box-approved": true
#       supervised: false
#     expect: {allow: false, because: ["portable"]}
test_alone if {
	answer := policy.decision with input as {"facts": {
		"labeled": true,
		"lockable": true,
		"portable": true,
		"box-approved": true,
		"supervised": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"portable"}
}

# What it allows in "A portable box at the fair, approved and watched",
# nothing these documents follow refuses outright in the standard it answers.
test_event_box_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"labeled": true,
			"lockable": true,
			"portable": true,
			"box-approved": true,
			"supervised": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["donation-boxes"].decision`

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
