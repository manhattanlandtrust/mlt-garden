# The examples of Treating everyone fairly, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["treating-everyone-fairly_test"]

import data.handbook.serenity.policies["treating-everyone-fairly"] as policy
import data.org.fairgarden.membership.policies["non-discrimination"] as standard
import rego.v1

# Example: Welcoming a new neighbor
# It turns on none of these.
# The answer should be yes.

# METADATA
# title: "Welcoming a new neighbor"
# custom:
#   example:
#     id: "welcome"
#     title: "Welcoming a new neighbor"
#     facts: {"protected-grounds": false}
#     expect: {allow: true}
test_welcome if {
	answer := policy.decision with input as {"facts": {"protected-grounds": false}}
	answer.allow == true
}

# Example: Turned away for their religion
# It turns on their race, culture, religion, sexual orientation, disability,
# gender or age.
# The answer should be no.

# METADATA
# title: "Turned away for their religion"
# custom:
#   example:
#     id: "turned-away"
#     title: "Turned away for their religion"
#     facts: {"protected-grounds": true}
#     expect: {allow: false, because: ["no-discrimination"]}
test_turned_away if {
	answer := policy.decision with input as {"facts": {"protected-grounds": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-discrimination"}
}

# What it allows in "Welcoming a new neighbor", nothing these documents follow
# refuses outright in the standard it answers.
test_welcome_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"protected-grounds": false,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["treating-everyone-fairly"].decision`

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
