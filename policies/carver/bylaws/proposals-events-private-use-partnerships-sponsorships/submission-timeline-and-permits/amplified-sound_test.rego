# The examples of Amplified sound, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["amplified-sound_test"]

import data.handbook.carver.policies["amplified-sound"] as policy
import data.org.fairgarden.events.policies["amplified-sound"] as standard
import rego.v1

# Example: A permitted concert
# It has every permit it needs.
# The answer should be yes.

# METADATA
# title: "A permitted concert"
# custom:
#   example:
#     id: "permitted"
#     title: "A permitted concert"
#     facts: {"sound-permit": true}
#     expect: {allow: true}
test_permitted if {
	answer := policy.decision with input as {"facts": {"sound-permit": true}}
	answer.allow == true
}

# Example: A DJ with no permit
# It lacks one.
# The answer should be no.

# METADATA
# title: "A DJ with no permit"
# custom:
#   example:
#     id: "no-permit"
#     title: "A DJ with no permit"
#     facts: {"sound-permit": false}
#     expect: {allow: false, because: ["permit"]}
test_no_permit if {
	answer := policy.decision with input as {"facts": {"sound-permit": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"permit"}
}

# What it allows in "A permitted concert", nothing these documents follow
# refuses outright in the standard it answers.
test_permitted_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"sound-permit": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["amplified-sound"].decision`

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
