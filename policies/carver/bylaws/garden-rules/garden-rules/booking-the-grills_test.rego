# The examples of Booking the picnic areas and grills, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["booking-the-grills_test"]

import data.handbook.carver.policies["booking-the-grills"] as policy
import data.org.fairgarden.operations.policies["space-booking"] as standard
import rego.v1

# Example: A confirmed cookout, cleaned up
# They reserved it, and it was confirmed and they cleaned up,
# and took the trash and food out.
# The answer should be yes.

# METADATA
# title: "A confirmed cookout, cleaned up"
# custom:
#   example:
#     id: "cookout"
#     title: "A confirmed cookout, cleaned up"
#     facts: {"space-free": true, "will-clean-up": true}
#     expect: {allow: true}
test_cookout if {
	answer := policy.decision with input as {"facts": {"space-free": true, "will-clean-up": true}}
	answer.allow == true
}

# Example: Lit without a reservation
# They did not reserve it and they cleaned up, and took the trash and food out.
# The answer should be no, because of (a).

# METADATA
# title: "Lit without a reservation"
# custom:
#   example:
#     id: "walk-in"
#     title: "Lit without a reservation"
#     facts: {"space-free": false, "will-clean-up": true}
#     expect: {allow: false, because: ["reserved"]}
test_walk_in if {
	answer := policy.decision with input as {"facts": {"space-free": false, "will-clean-up": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"reserved"}
}

# Example: Trash left by the grill
# They reserved it, and it was confirmed and they left it.
# The answer should be no, because of (b).

# METADATA
# title: "Trash left by the grill"
# custom:
#   example:
#     id: "mess"
#     title: "Trash left by the grill"
#     facts: {"space-free": true, "will-clean-up": false}
#     expect: {allow: false, because: ["clean"]}
test_mess if {
	answer := policy.decision with input as {"facts": {"space-free": true, "will-clean-up": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"clean"}
}

# What it allows in "A confirmed cookout, cleaned up",
# nothing these documents follow refuses outright in the standard it answers.
test_cookout_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"space-free": true,
			"will-clean-up": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["booking-the-grills"].decision`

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
