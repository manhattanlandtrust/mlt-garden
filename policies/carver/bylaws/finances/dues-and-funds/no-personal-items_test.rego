# The examples of No personal items, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["no-personal-items_test"]

import data.handbook.carver.policies["no-personal-items"] as policy
import data.org.fairgarden.finances.policies["personal-use"] as standard
import rego.v1

# Example: A new hose for the garden
# It is for the garden.
# The answer should be yes.

# METADATA
# title: "A new hose for the garden"
# custom:
#   example:
#     id: "hose"
#     title: "A new hose for the garden"
#     facts: {"personal-item": false}
#     expect: {allow: true}
test_hose if {
	answer := policy.decision with input as {"facts": {"personal-item": false}}
	answer.allow == true
}

# Example: Gloves to keep
# It is for something personal.
# The answer should be no.

# METADATA
# title: "Gloves to keep"
# custom:
#   example:
#     id: "gloves"
#     title: "Gloves to keep"
#     facts: {"personal-item": true}
#     expect: {allow: false, because: ["garden"]}
test_gloves if {
	answer := policy.decision with input as {"facts": {"personal-item": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"garden"}
}

# What it allows in "A new hose for the garden", nothing these documents follow
# refuses outright in the standard it answers.
test_hose_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"personal-item": false,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["no-personal-items"].decision`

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
