# The examples of Private use, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook.carver.tests["private-use_test"]

import data.handbook.carver.policies["private-use"] as policy
import data.org.fairgarden.operations.policies["private-use"] as standard
import rego.v1

# Example: A birthday picnic, approved
# A proposal for it, as private use, was submitted,
# the Executive Committee approved it, and it is not.
# The answer should be yes.

# METADATA
# title: "A birthday picnic, approved"
# custom:
#   example:
#     id: "birthday"
#     title: "A birthday picnic, approved"
#     facts:
#       "proposal-submitted": true
#       "executive-approved": true
#       "promoted-as-official": false
#     expect: {allow: true}
test_birthday if {
	answer := policy.decision with input as {"facts": {
		"proposal-submitted": true,
		"executive-approved": true,
		"promoted-as-official": false,
	}}
	answer.allow == true
}

# Example: A party nobody asked about
# None was, the Executive Committee approved it, and it is not.
# The answer should be no, because of (a).

# METADATA
# title: "A party nobody asked about"
# custom:
#   example:
#     id: "unasked"
#     title: "A party nobody asked about"
#     facts:
#       "proposal-submitted": false
#       "executive-approved": true
#       "promoted-as-official": false
#     expect: {allow: false, because: ["approved"]}
test_unasked if {
	answer := policy.decision with input as {"facts": {
		"proposal-submitted": false,
		"executive-approved": true,
		"promoted-as-official": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# Example: Promoted as a garden event
# A proposal for it, as private use, was submitted,
# the Executive Committee approved it, and it is promoted as the garden’s own.
# The answer should be no, because of (b).

# METADATA
# title: "Promoted as a garden event"
# custom:
#   example:
#     id: "flyer"
#     title: "Promoted as a garden event"
#     facts:
#       "proposal-submitted": true
#       "executive-approved": true
#       "promoted-as-official": true
#     expect: {allow: false, because: ["not-official"]}
test_flyer if {
	answer := policy.decision with input as {"facts": {
		"proposal-submitted": true,
		"executive-approved": true,
		"promoted-as-official": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"not-official"}
}

# What it allows in "A birthday picnic, approved",
# nothing these documents follow refuses outright in the standard it answers.
test_birthday_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"proposal-submitted": true,
			"executive-approved": true,
			"promoted-as-official": false,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["private-use"].decision`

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
