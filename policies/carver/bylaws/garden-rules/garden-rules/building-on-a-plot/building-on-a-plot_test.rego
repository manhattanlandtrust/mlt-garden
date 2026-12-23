# The examples of Building on a plot, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["building-on-a-plot_test"]

import data.handbook.carver.policies["building-on-a-plot"] as policy
import data.org.fairgarden.operations.policies.structures as standard
import rego.v1

# Example: An approved four-foot trellis
# It was approved first and its height is 4 feet.
# The answer should be yes.

# METADATA
# title: "An approved four-foot trellis"
# custom:
#   example:
#     id: "trellis"
#     title: "An approved four-foot trellis"
#     facts: {"structure-approved": true, "structure-height": 4}
#     expect: {allow: true}
test_trellis if {
	answer := policy.decision with input as {"facts": {"structure-approved": true, "structure-height": 4}}
	answer.allow == true
}

# Example: A seven-foot trellis
# It was approved first and its height is 7 feet.
# The answer should be no.

# METADATA
# title: "A seven-foot trellis"
# custom:
#   example:
#     id: "tall"
#     title: "A seven-foot trellis"
#     facts: {"structure-approved": true, "structure-height": 7}
#     expect: {allow: false, because: ["approved"]}
test_tall if {
	answer := policy.decision with input as {"facts": {"structure-approved": true, "structure-height": 7}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# Example: A trellis put up unasked
# It was not and its height is 4 feet.
# The answer should be no.

# METADATA
# title: "A trellis put up unasked"
# custom:
#   example:
#     id: "unasked"
#     title: "A trellis put up unasked"
#     facts: {"structure-approved": false, "structure-height": 4}
#     expect: {allow: false, because: ["approved"]}
test_unasked if {
	answer := policy.decision with input as {"facts": {"structure-approved": false, "structure-height": 4}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# What it allows in "An approved four-foot trellis",
# nothing these documents follow refuses outright in the standard it answers.
test_trellis_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"structure-approved": true,
			"structure-height": 4,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["building-on-a-plot"].decision`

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
