# The examples of A sponsored organization, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["a-sponsored-organization_test"]

import data.handbook.carver.policies["a-sponsored-organization"] as policy
import data.org.fairgarden.membership.policies["sponsored-organizations"] as standard
import rego.v1

# Example: A nonprofit with a weekly program
# It meets every requirement of a group organization,
# the general meetings a representative attended this season is 2,
# it keeps Garden Leadership told, it keeps to its terms and the rules,
# and its annual contribution was accepted.
# The answer should be yes.

# METADATA
# title: "A nonprofit with a weekly program"
# custom:
#   example:
#     id: "nonprofit"
#     title: "A nonprofit with a weekly program"
#     facts:
#       "group-requirements-met": true
#       "representative-meetings": 2
#       "in-touch": true
#       "terms-kept": true
#       "contribution-accepted": true
#     expect: {allow: true}
test_nonprofit if {
	answer := policy.decision with input as {"facts": {
		"group-requirements-met": true,
		"representative-meetings": 2,
		"in-touch": true,
		"terms-kept": true,
		"contribution-accepted": true,
	}}
	answer.allow == true
}

# Example: Not yet a group member
# It does not, the general meetings a representative attended this season is 2,
# it keeps Garden Leadership told, it keeps to its terms and the rules,
# and its annual contribution was accepted.
# The answer should be no, because of (a).

# METADATA
# title: "Not yet a group member"
# custom:
#   example:
#     id: "not-a-group"
#     title: "Not yet a group member"
#     facts:
#       "group-requirements-met": false
#       "representative-meetings": 2
#       "in-touch": true
#       "terms-kept": true
#       "contribution-accepted": true
#     expect: {allow: false, because: ["group"]}
test_not_a_group if {
	answer := policy.decision with input as {"facts": {
		"group-requirements-met": false,
		"representative-meetings": 2,
		"in-touch": true,
		"terms-kept": true,
		"contribution-accepted": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"group"}
}

# Example: At one meeting
# It meets every requirement of a group organization,
# the general meetings a representative attended this season is 1,
# it keeps Garden Leadership told, it keeps to its terms and the rules,
# and its annual contribution was accepted.
# The answer should be no, because of (b).

# METADATA
# title: "At one meeting"
# custom:
#   example:
#     id: "once"
#     title: "At one meeting"
#     facts:
#       "group-requirements-met": true
#       "representative-meetings": 1
#       "in-touch": true
#       "terms-kept": true
#       "contribution-accepted": true
#     expect: {allow: false, because: ["meetings"]}
test_once if {
	answer := policy.decision with input as {"facts": {
		"group-requirements-met": true,
		"representative-meetings": 1,
		"in-touch": true,
		"terms-kept": true,
		"contribution-accepted": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"meetings"}
}

# Example: Its representatives went silent
# It meets every requirement of a group organization,
# the general meetings a representative attended this season is 2, it does not,
# it keeps to its terms and the rules, and its annual contribution was accepted.
# The answer should be no, because of (c).

# METADATA
# title: "Its representatives went silent"
# custom:
#   example:
#     id: "silent"
#     title: "Its representatives went silent"
#     facts:
#       "group-requirements-met": true
#       "representative-meetings": 2
#       "in-touch": false
#       "terms-kept": true
#       "contribution-accepted": true
#     expect: {allow: false, because: ["in-touch"]}
test_silent if {
	answer := policy.decision with input as {"facts": {
		"group-requirements-met": true,
		"representative-meetings": 2,
		"in-touch": false,
		"terms-kept": true,
		"contribution-accepted": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-touch"}
}

# Example: No contribution
# It meets every requirement of a group organization,
# the general meetings a representative attended this season is 2,
# it keeps Garden Leadership told, it keeps to its terms and the rules,
# and it has none accepted.
# The answer should be no, because of (d).

# METADATA
# title: "No contribution"
# custom:
#   example:
#     id: "none"
#     title: "No contribution"
#     facts:
#       "group-requirements-met": true
#       "representative-meetings": 2
#       "in-touch": true
#       "terms-kept": true
#       "contribution-accepted": false
#     expect: {allow: false, because: ["contribution"]}
test_none if {
	answer := policy.decision with input as {"facts": {
		"group-requirements-met": true,
		"representative-meetings": 2,
		"in-touch": true,
		"terms-kept": true,
		"contribution-accepted": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"contribution"}
}

# What it allows in "A nonprofit with a weekly program",
# nothing these documents follow refuses outright in the standard it answers.
test_nonprofit_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"group-requirements-met": true,
			"representative-meetings": 2,
			"in-touch": true,
			"terms-kept": true,
			"contribution-accepted": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["a-sponsored-organization"].decision`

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
