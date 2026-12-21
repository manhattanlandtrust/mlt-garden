# The examples of Keeping a bed, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook.serenity.tests["keeping-a-bed_test"]

import data.handbook.serenity.policies["keeping-a-bed"] as policy
import data.org.fairgarden.operations.policies["resource-keeping"] as standard
import rego.v1

# Example: Tended all season
# They keep it up, clean of trash and debris.
# The answer should be yes.

# METADATA
# title: "Tended all season"
# custom:
#   example:
#     id: "tended"
#     title: "Tended all season"
#     facts: {"kept-up": true}
#     expect: {allow: true}
test_tended if {
	answer := policy.decision with input as {"facts": {"kept-up": true}}
	answer.allow == true
}

# Example: Overgrown, and full of trash
# They have let it go.
# The answer should be no.

# METADATA
# title: "Overgrown, and full of trash"
# custom:
#   example:
#     id: "weedy"
#     title: "Overgrown, and full of trash"
#     facts: {"kept-up": false}
#     expect: {allow: false, because: ["kept"]}
test_weedy if {
	answer := policy.decision with input as {"facts": {"kept-up": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"kept"}
}

# What it allows in "Tended all season", nothing these documents follow refuses
# outright in the standard it answers.
test_tended_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"kept-up": true}, "tenant": "serenity"}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["keeping-a-bed"].decision`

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
