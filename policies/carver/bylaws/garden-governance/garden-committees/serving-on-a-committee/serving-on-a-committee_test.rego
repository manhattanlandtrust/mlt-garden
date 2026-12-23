# The examples of Serving on a committee, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["serving-on-a-committee_test"]

import data.handbook.carver.policies["serving-on-a-committee"] as policy
import data.org.fairgarden.membership.policies["committee-service"] as standard
import rego.v1

# Example: On the Compost Committee
# They are on a committee and they do not.
# The answer should be yes.

# METADATA
# title: "On the Compost Committee"
# custom:
#   example:
#     id: "compost"
#     title: "On the Compost Committee"
#     facts: {"on-a-committee": true, "on-the-executive": false}
#     expect: {allow: true}
test_compost if {
	answer := policy.decision with input as {"facts": {"on-a-committee": true, "on-the-executive": false}}
	answer.allow == true
}

# Example: The Treasurer
# They are on none and they serve on the Executive Committee.
# The answer should be yes.

# METADATA
# title: "The Treasurer"
# custom:
#   example:
#     id: "officer"
#     title: "The Treasurer"
#     facts: {"on-a-committee": false, "on-the-executive": true}
#     expect: {allow: true}
test_officer if {
	answer := policy.decision with input as {"facts": {"on-a-committee": false, "on-the-executive": true}}
	answer.allow == true
}

# Example: On no committee
# They are on none and they do not.
# The answer should be no.

# METADATA
# title: "On no committee"
# custom:
#   example:
#     id: "none"
#     title: "On no committee"
#     facts: {"on-a-committee": false, "on-the-executive": false}
#     expect: {allow: false, because: ["on-one"]}
test_none if {
	answer := policy.decision with input as {"facts": {"on-a-committee": false, "on-the-executive": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"on-one"}
}

# What it allows in "On the Compost Committee", nothing these documents follow
# refuses outright in the standard it answers.
test_compost_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"on-a-committee": true,
			"on-the-executive": false,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "The Treasurer", nothing these documents follow refuses
# outright in the standard it answers.
test_officer_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"on-a-committee": false,
			"on-the-executive": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["serving-on-a-committee"].decision`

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
