# The examples of An emergency suspension, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["an-emergency-suspension_test"]

import data.handbook.carver.policies["an-emergency-suspension"] as policy
import data.org.fairgarden.membership.policies["emergency-suspension"] as standard
import rego.v1

# Example: A threat of violence, three officers agreeing
# There is a reasonable basis to believe their access is an immediate risk,
# the members of the Executive Committee approving it is 3,
# every officer involved recused themselves, and it goes to the next
# member meeting.
# The answer should be yes.

# METADATA
# title: "A threat of violence, three officers agreeing"
# custom:
#   example:
#     id: "threat"
#     title: "A threat of violence, three officers agreeing"
#     facts:
#       "immediate-risk": true
#       "executive-approving": 3
#       "involved-recused": true
#       "reviewed-at-next-meeting": true
#     expect: {allow: true}
test_threat if {
	answer := policy.decision with input as {"facts": {
		"immediate-risk": true,
		"executive-approving": 3,
		"involved-recused": true,
		"reviewed-at-next-meeting": true,
	}}
	answer.allow == true
}

# Example: Annoying, but no risk
# There is no such basis, the members of the Executive Committee approving it is
# 3, every officer involved recused themselves, and it goes to the next
# member meeting.
# The answer should be no, because of (a).

# METADATA
# title: "Annoying, but no risk"
# custom:
#   example:
#     id: "annoying"
#     title: "Annoying, but no risk"
#     facts:
#       "immediate-risk": false
#       "executive-approving": 3
#       "involved-recused": true
#       "reviewed-at-next-meeting": true
#     expect: {allow: false, because: ["risk"]}
test_annoying if {
	answer := policy.decision with input as {"facts": {
		"immediate-risk": false,
		"executive-approving": 3,
		"involved-recused": true,
		"reviewed-at-next-meeting": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"risk"}
}

# Example: Two officers
# There is a reasonable basis to believe their access is an immediate risk,
# the members of the Executive Committee approving it is 2,
# every officer involved recused themselves, and it goes to the next
# member meeting.
# The answer should be no, because of (b).

# METADATA
# title: "Two officers"
# custom:
#   example:
#     id: "two"
#     title: "Two officers"
#     facts:
#       "immediate-risk": true
#       "executive-approving": 2
#       "involved-recused": true
#       "reviewed-at-next-meeting": true
#     expect: {allow: false, because: ["three"]}
test_two if {
	answer := policy.decision with input as {"facts": {
		"immediate-risk": true,
		"executive-approving": 2,
		"involved-recused": true,
		"reviewed-at-next-meeting": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"three"}
}

# Example: Kept from the members
# There is a reasonable basis to believe their access is an immediate risk,
# the members of the Executive Committee approving it is 3,
# every officer involved recused themselves, and it does not.
# The answer should be no, because of (c).

# METADATA
# title: "Kept from the members"
# custom:
#   example:
#     id: "quiet"
#     title: "Kept from the members"
#     facts:
#       "immediate-risk": true
#       "executive-approving": 3
#       "involved-recused": true
#       "reviewed-at-next-meeting": false
#     expect: {allow: false, because: ["reviewed"]}
test_quiet if {
	answer := policy.decision with input as {"facts": {
		"immediate-risk": true,
		"executive-approving": 3,
		"involved-recused": true,
		"reviewed-at-next-meeting": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"reviewed"}
}

# What it allows in "A threat of violence, three officers agreeing",
# nothing these documents follow refuses outright in the standard it answers.
test_threat_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"immediate-risk": true,
			"executive-approving": 3,
			"involved-recused": true,
			"reviewed-at-next-meeting": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["an-emergency-suspension"].decision`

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
