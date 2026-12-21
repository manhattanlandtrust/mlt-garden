# The examples of Cleaning up a plot, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["cleaning-up-a-plot_test"]

import data.handbook.carver.policies["cleaning-up-a-plot"] as policy
import data.org.fairgarden.operations.policies["cleanup-deadline"] as standard
import rego.v1

# Example: Cleaned up in October
# They cleaned up their plot in time.
# The answer should be yes.

# METADATA
# title: "Cleaned up in October"
# custom:
#   example:
#     id: "clean"
#     title: "Cleaned up in October"
#     facts: {"cleaned-up": true}
#     expect: {allow: true}
test_clean if {
	answer := policy.decision with input as {"facts": {"cleaned-up": true}}
	answer.allow == true
}

# Example: Dead vines left into December
# They did not.
# The answer should be no.

# METADATA
# title: "Dead vines left into December"
# custom:
#   example:
#     id: "left"
#     title: "Dead vines left into December"
#     facts: {"cleaned-up": false}
#     expect: {allow: false, because: ["cleaned"]}
test_left if {
	answer := policy.decision with input as {"facts": {"cleaned-up": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"cleaned"}
}

# What it allows in "Cleaned up in October", nothing these documents follow
# refuses outright in the standard it answers.
test_clean_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"cleaned-up": true}, "tenant": "carver"}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["cleaning-up-a-plot"].decision`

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
