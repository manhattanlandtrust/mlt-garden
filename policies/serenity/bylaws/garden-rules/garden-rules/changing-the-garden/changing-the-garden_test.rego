# The examples of Changing the garden, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.serenity.tests["changing-the-garden_test"]

import data.handbook.serenity.policies["changing-the-garden"] as policy
import data.org.fairgarden.operations.policies["design-approval"] as standard
import rego.v1

# Example: A new arbor, approved
# The general membership approved it.
# The answer should be yes.

# METADATA
# title: "A new arbor, approved"
# custom:
#   example:
#     id: "arbor"
#     title: "A new arbor, approved"
#     facts: {"design-approved": true}
#     expect: {allow: true}
test_arbor if {
	answer := policy.decision with input as {"facts": {"design-approved": true}}
	answer.allow == true
}

# Example: A shed put up unasked
# The general membership has not approved it.
# The answer should be no.

# METADATA
# title: "A shed put up unasked"
# custom:
#   example:
#     id: "unapproved"
#     title: "A shed put up unasked"
#     facts: {"design-approved": false}
#     expect: {allow: false, because: ["approved"]}
test_unapproved if {
	answer := policy.decision with input as {"facts": {"design-approved": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# What it allows in "A new arbor, approved", nothing these documents follow
# refuses outright in the standard it answers.
test_arbor_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"design-approved": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["changing-the-garden"].decision`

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
