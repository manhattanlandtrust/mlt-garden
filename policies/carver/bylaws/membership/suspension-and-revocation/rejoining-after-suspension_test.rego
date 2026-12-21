# The examples of Rejoining after suspension or revocation, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["rejoining-after-suspension_test"]

import data.handbook.carver.policies["rejoining-after-suspension"] as policy
import data.org.fairgarden.membership.policies.readmission as standard
import rego.v1

# Example: The next spring, every step done
# The Season Suspension Period has passed, it has not,
# and every membership requirement is met.
# The answer should be yes.

# METADATA
# title: "The next spring, every step done"
# custom:
#   example:
#     id: "next-spring"
#     title: "The next spring, every step done"
#     facts:
#       "next-season": true
#       "members-voted": false
#       "requirements-met": true
#     expect: {allow: true}
test_next_spring if {
	answer := policy.decision with input as {"facts": {
		"next-season": true,
		"members-voted": false,
		"requirements-met": true,
	}}
	answer.allow == true
}

# Example: Revoked, then voted back
# It has not, the membership voted them back in, and every membership
# requirement is met.
# The answer should be yes.

# METADATA
# title: "Revoked, then voted back"
# custom:
#   example:
#     id: "voted-back"
#     title: "Revoked, then voted back"
#     facts:
#       "next-season": false
#       "members-voted": true
#       "requirements-met": true
#     expect: {allow: true}
test_voted_back if {
	answer := policy.decision with input as {"facts": {
		"next-season": false,
		"members-voted": true,
		"requirements-met": true,
	}}
	answer.allow == true
}

# Example: Mid-suspension
# It has not, it has not, and every membership requirement is met.
# The answer should be no, because of (a).

# METADATA
# title: "Mid-suspension"
# custom:
#   example:
#     id: "too-soon"
#     title: "Mid-suspension"
#     facts:
#       "next-season": false
#       "members-voted": false
#       "requirements-met": true
#     expect: {allow: false, because: ["passed"]}
test_too_soon if {
	answer := policy.decision with input as {"facts": {
		"next-season": false,
		"members-voted": false,
		"requirements-met": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"passed"}
}

# Example: Back the next spring, dues unpaid
# The Season Suspension Period has passed, it has not, and one is not.
# The answer should be no, because of (b).

# METADATA
# title: "Back the next spring, dues unpaid"
# custom:
#   example:
#     id: "dues-unpaid"
#     title: "Back the next spring, dues unpaid"
#     facts:
#       "next-season": true
#       "members-voted": false
#       "requirements-met": false
#     expect: {allow: false, because: ["requirements"]}
test_dues_unpaid if {
	answer := policy.decision with input as {"facts": {
		"next-season": true,
		"members-voted": false,
		"requirements-met": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"requirements"}
}

# What it allows in "The next spring, every step done",
# nothing these documents follow refuses outright in the standard it answers.
test_next_spring_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"next-season": true,
			"members-voted": false,
			"requirements-met": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Revoked, then voted back", nothing these documents follow
# refuses outright in the standard it answers.
test_voted_back_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"next-season": false,
			"members-voted": true,
			"requirements-met": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["rejoining-after-suspension"].decision`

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
