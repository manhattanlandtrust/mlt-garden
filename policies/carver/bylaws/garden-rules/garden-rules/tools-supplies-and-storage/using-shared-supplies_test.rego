# The examples of Using shared supplies, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["using-shared-supplies_test"]

import data.handbook.carver.policies["using-shared-supplies"] as policy
import data.org.fairgarden.operations.policies["shared-supplies"] as standard
import rego.v1

# Example: A bag of soil
# What they use is soil and it did not.
# The answer should be yes.

# METADATA
# title: "A bag of soil"
# custom:
#   example:
#     id: "soil"
#     title: "A bag of soil"
#     facts: {supply: "soil", "written-permission": false}
#     expect: {allow: true}
test_soil if {
	answer := policy.decision with input as {"facts": {"supply": "soil", "written-permission": false}}
	answer.allow == true
}

# Example: Mulch, with written permission
# What they use is mulch, plants or other supplies
# and Garden Management gave written permission.
# The answer should be yes.

# METADATA
# title: "Mulch, with written permission"
# custom:
#   example:
#     id: "allowed"
#     title: "Mulch, with written permission"
#     facts: {supply: "other", "written-permission": true}
#     expect: {allow: true}
test_allowed if {
	answer := policy.decision with input as {"facts": {"supply": "other", "written-permission": true}}
	answer.allow == true
}

# Example: Mulch for a plot, unasked
# What they use is mulch, plants or other supplies and it did not.
# The answer should be no.

# METADATA
# title: "Mulch for a plot, unasked"
# custom:
#   example:
#     id: "mulch"
#     title: "Mulch for a plot, unasked"
#     facts: {supply: "other", "written-permission": false}
#     expect: {allow: false, because: ["tools-and-soil"]}
test_mulch if {
	answer := policy.decision with input as {"facts": {"supply": "other", "written-permission": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"tools-and-soil"}
}

# What it allows in "A bag of soil", nothing these documents follow refuses
# outright in the standard it answers.
test_soil_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"supply": "soil",
			"written-permission": false,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Mulch, with written permission",
# nothing these documents follow refuses outright in the standard it answers.
test_allowed_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"supply": "other",
			"written-permission": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["using-shared-supplies"].decision`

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
