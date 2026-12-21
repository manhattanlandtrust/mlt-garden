# The examples of Taking on a partnership, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["taking-on-a-partnership_test"]

import data.handbook.carver.policies["taking-on-a-partnership"] as policy
import data.org.fairgarden.procedure.policies.partnerships as standard
import rego.v1

# Example: A nursery donating seedlings, approved by both
# The Executive Committee approved it, the Special Projects Committee approved
# it, it was discussed at a general member meeting,
# its proposal discloses its terms, and MLT’s requirements are met.
# The answer should be yes.

# METADATA
# title: "A nursery donating seedlings, approved by both"
# custom:
#   example:
#     id: "nursery"
#     title: "A nursery donating seedlings, approved by both"
#     facts:
#       "executive-approved": true
#       "committee-approved": true
#       "discussed-at-meeting": true
#       "discloses-the-terms": true
#       "parent-requirements-met": true
#     expect: {allow: true}
test_nursery if {
	answer := policy.decision with input as {"facts": {
		"executive-approved": true,
		"committee-approved": true,
		"discussed-at-meeting": true,
		"discloses-the-terms": true,
		"parent-requirements-met": true,
	}}
	answer.allow == true
}

# Example: Only the Executive Committee
# The Executive Committee approved it, it has not,
# it was discussed at a general member meeting, its proposal discloses its
# terms, and MLT’s requirements are met.
# The answer should be no, because of (a).

# METADATA
# title: "Only the Executive Committee"
# custom:
#   example:
#     id: "one"
#     title: "Only the Executive Committee"
#     facts:
#       "executive-approved": true
#       "committee-approved": false
#       "discussed-at-meeting": true
#       "discloses-the-terms": true
#       "parent-requirements-met": true
#     expect: {allow: false, because: ["both"]}
test_one if {
	answer := policy.decision with input as {"facts": {
		"executive-approved": true,
		"committee-approved": false,
		"discussed-at-meeting": true,
		"discloses-the-terms": true,
		"parent-requirements-met": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"both"}
}

# Example: Its financial terms kept back
# The Executive Committee approved it, the Special Projects Committee approved
# it, it was discussed at a general member meeting, it does not,
# and MLT’s requirements are met.
# The answer should be no, because of (b).

# METADATA
# title: "Its financial terms kept back"
# custom:
#   example:
#     id: "undisclosed"
#     title: "Its financial terms kept back"
#     facts:
#       "executive-approved": true
#       "committee-approved": true
#       "discussed-at-meeting": true
#       "discloses-the-terms": false
#       "parent-requirements-met": true
#     expect: {allow: false, because: ["heard"]}
test_undisclosed if {
	answer := policy.decision with input as {"facts": {
		"executive-approved": true,
		"committee-approved": true,
		"discussed-at-meeting": true,
		"discloses-the-terms": false,
		"parent-requirements-met": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"heard"}
}

# Example: Before MLT’s say
# The Executive Committee approved it, the Special Projects Committee approved
# it, it was discussed at a general member meeting,
# its proposal discloses its terms, and they are not.
# The answer should be no, because of (c).

# METADATA
# title: "Before MLT’s say"
# custom:
#   example:
#     id: "no-mlt"
#     title: "Before MLT’s say"
#     facts:
#       "executive-approved": true
#       "committee-approved": true
#       "discussed-at-meeting": true
#       "discloses-the-terms": true
#       "parent-requirements-met": false
#     expect: {allow: false, because: ["mlt"]}
test_no_mlt if {
	answer := policy.decision with input as {"facts": {
		"executive-approved": true,
		"committee-approved": true,
		"discussed-at-meeting": true,
		"discloses-the-terms": true,
		"parent-requirements-met": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"mlt"}
}

# What it allows in "A nursery donating seedlings, approved by both",
# nothing these documents follow refuses outright in the standard it answers.
test_nursery_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"executive-approved": true,
			"committee-approved": true,
			"discussed-at-meeting": true,
			"discloses-the-terms": true,
			"parent-requirements-met": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["taking-on-a-partnership"].decision`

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
