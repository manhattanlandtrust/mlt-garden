# The examples of Planting by June, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["planting-by-june_test"]

import data.handbook.carver.policies["planting-by-june"] as policy
import data.org.fairgarden.operations.policies["planting-deadline"] as standard
import rego.v1

# Example: Seedlings in by May
# They tended or started planting it in time.
# The answer should be yes.

# METADATA
# title: "Seedlings in by May"
# custom:
#   example:
#     id: "planted"
#     title: "Seedlings in by May"
#     facts: {planted: true}
#     expect: {allow: true}
test_planted if {
	answer := policy.decision with input as {"facts": {"planted": true}}
	answer.allow == true
}

# Example: Still bare on June 2
# They did not.
# The answer should be no.

# METADATA
# title: "Still bare on June 2"
# custom:
#   example:
#     id: "bare"
#     title: "Still bare on June 2"
#     facts: {planted: false}
#     expect: {allow: false, because: ["planted"]}
test_bare if {
	answer := policy.decision with input as {"facts": {"planted": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"planted"}
}

# What it allows in "Seedlings in by May", nothing these documents follow
# refuses outright in the standard it answers.
test_planted_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"planted": true}, "tenant": "carver"}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["planting-by-june"].decision`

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
