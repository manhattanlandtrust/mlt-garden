# The examples of One position each, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["one-position-each_test"]

import data.handbook.carver.policies["one-position-each"] as policy
import data.org.fairgarden.membership.policies["holding-office"] as standard
import rego.v1

# Example: One office
# They hold no other.
# The answer should be yes.

# METADATA
# title: "One office"
# custom:
#   example:
#     id: "one"
#     title: "One office"
#     facts: {"holds-another-office": false}
#     expect: {allow: true}
test_one if {
	answer := policy.decision with input as {"facts": {"holds-another-office": false}}
	answer.allow == true
}

# Example: The Treasurer standing for Secretary
# They hold another officer position.
# The answer should be no.

# METADATA
# title: "The Treasurer standing for Secretary"
# custom:
#   example:
#     id: "two"
#     title: "The Treasurer standing for Secretary"
#     facts: {"holds-another-office": true}
#     expect: {allow: false, because: ["one"]}
test_two if {
	answer := policy.decision with input as {"facts": {"holds-another-office": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"one"}
}

# What it allows in "One office", nothing these documents follow refuses
# outright in the standard it answers.
test_one_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"holds-another-office": false,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["one-position-each"].decision`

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
