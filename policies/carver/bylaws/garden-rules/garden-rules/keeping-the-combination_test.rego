# The examples of Keeping the combination, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["keeping-the-combination_test"]

import data.handbook.carver.policies["keeping-the-combination"] as policy
import data.org.fairgarden.operations.policies["key-care"] as standard
import rego.v1

# Example: Everything locked, combination kept
# They kept it to members, they locked the gate, and they locked the shed
# and compost doors.
# The answer should be yes.

# METADATA
# title: "Everything locked, combination kept"
# custom:
#   example:
#     id: "locked"
#     title: "Everything locked, combination kept"
#     facts:
#       "copied-or-handed-on": false
#       "gate-locked": true
#       "property-secured": true
#     expect: {allow: true}
test_locked if {
	answer := policy.decision with input as {"facts": {
		"copied-or-handed-on": false,
		"gate-locked": true,
		"property-secured": true,
	}}
	answer.allow == true
}

# Example: Told to a friend
# They shared it with a non-member, they locked the gate,
# and they locked the shed and compost doors.
# The answer should be no, because of (a).

# METADATA
# title: "Told to a friend"
# custom:
#   example:
#     id: "shared"
#     title: "Told to a friend"
#     facts:
#       "copied-or-handed-on": true
#       "gate-locked": true
#       "property-secured": true
#     expect: {allow: false, because: ["shared"]}
test_shared if {
	answer := policy.decision with input as {"facts": {
		"copied-or-handed-on": true,
		"gate-locked": true,
		"property-secured": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"shared"}
}

# Example: The shed left open
# They kept it to members, they locked the gate, and they left them open.
# The answer should be no, because of (b).

# METADATA
# title: "The shed left open"
# custom:
#   example:
#     id: "shed-open"
#     title: "The shed left open"
#     facts:
#       "copied-or-handed-on": false
#       "gate-locked": true
#       "property-secured": false
#     expect: {allow: false, because: ["locked"]}
test_shed_open if {
	answer := policy.decision with input as {"facts": {
		"copied-or-handed-on": false,
		"gate-locked": true,
		"property-secured": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"locked"}
}

# What it allows in "Everything locked, combination kept",
# nothing these documents follow refuses outright in the standard it answers.
test_locked_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"copied-or-handed-on": false,
			"gate-locked": true,
			"property-secured": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["keeping-the-combination"].decision`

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
