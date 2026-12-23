# The examples of Opening the gate, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["opening-the-gate_test"]

import data.handbook.carver.policies["opening-the-gate"] as policy
import data.org.fairgarden.operations.policies["open-gate"] as standard
import rego.v1

# Example: Ten minutes of watering
# How long they are working there is 20 minutes and it is daylight.
# The answer should be yes.

# METADATA
# title: "Ten minutes of watering"
# custom:
#   example:
#     id: "quick"
#     title: "Ten minutes of watering"
#     facts: {"minutes-working": 20, daylight: true}
#     expect: {allow: true}
test_quick if {
	answer := policy.decision with input as {"facts": {"minutes-working": 20, "daylight": true}}
	answer.allow == true
}

# Example: Watering after sunset
# How long they are working there is 60 minutes and it is after sunset.
# The answer should be yes.

# METADATA
# title: "Watering after sunset"
# custom:
#   example:
#     id: "evening"
#     title: "Watering after sunset"
#     facts: {"minutes-working": 60, daylight: false}
#     expect: {allow: true}
test_evening if {
	answer := policy.decision with input as {"facts": {"minutes-working": 60, "daylight": false}}
	answer.allow == true
}

# Example: Two hours of weeding on a sunny afternoon
# How long they are working there is 120 minutes and it is daylight.
# The answer should be no.

# METADATA
# title: "Two hours of weeding on a sunny afternoon"
# custom:
#   example:
#     id: "long-day"
#     title: "Two hours of weeding on a sunny afternoon"
#     facts: {"minutes-working": 120, daylight: true}
#     expect: {allow: false, because: ["short-or-dark"]}
test_long_day if {
	answer := policy.decision with input as {"facts": {"minutes-working": 120, "daylight": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"short-or-dark"}
}

# What it allows in "Ten minutes of watering", nothing these documents follow
# refuses outright in the standard it answers.
test_quick_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"minutes-working": 20,
			"daylight": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Watering after sunset", nothing these documents follow
# refuses outright in the standard it answers.
test_evening_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"minutes-working": 60,
			"daylight": false,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["opening-the-gate"].decision`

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
