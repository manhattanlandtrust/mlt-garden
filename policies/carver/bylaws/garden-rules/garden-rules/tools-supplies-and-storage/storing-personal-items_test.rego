# The examples of Storing personal items, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["storing-personal-items_test"]

import data.handbook.carver.policies["storing-personal-items"] as policy
import data.org.fairgarden.operations.policies["personal-storage"] as standard
import rego.v1

# Example: Seed trays, with permission
# They had permission first.
# The answer should be yes.

# METADATA
# title: "Seed trays, with permission"
# custom:
#   example:
#     id: "allowed"
#     title: "Seed trays, with permission"
#     facts: {"storage-allowed": true}
#     expect: {allow: true}
test_allowed if {
	answer := policy.decision with input as {"facts": {"storage-allowed": true}}
	answer.allow == true
}

# Example: A folding chair left unasked
# They did not.
# The answer should be no.

# METADATA
# title: "A folding chair left unasked"
# custom:
#   example:
#     id: "chair"
#     title: "A folding chair left unasked"
#     facts: {"storage-allowed": false}
#     expect: {allow: false, because: ["permission"]}
test_chair if {
	answer := policy.decision with input as {"facts": {"storage-allowed": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"permission"}
}

# What it allows in "Seed trays, with permission",
# nothing these documents follow refuses outright in the standard it answers.
test_allowed_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"storage-allowed": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["storing-personal-items"].decision`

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
