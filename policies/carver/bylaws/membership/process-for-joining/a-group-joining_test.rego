# The examples of A group organization joining, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["a-group-joining_test"]

import data.handbook.carver.policies["a-group-joining"] as policy
import data.org.fairgarden.membership.policies["group-membership"] as standard
import rego.v1

# Example: A school’s garden club, every step done
# The number of its designated representatives is 2,
# the volunteer hours it has done is 1.5 hours, it joined a committee,
# a representative attended a garden meeting, it paid the seasonal plot fee,
# its representatives completed the form, and its representatives agreed to the
# bylaws and rules.
# The answer should be yes.

# METADATA
# title: "A school’s garden club, every step done"
# custom:
#   example:
#     id: "school"
#     title: "A school’s garden club, every step done"
#     facts:
#       representatives: 2
#       "applicant-hours": 1.5
#       "joined-a-committee": true
#       "came-to-a-meeting": true
#       "fee-paid": true
#       "form-completed": true
#       "agreement-signed": true
#     expect: {allow: true}
test_school if {
	answer := policy.decision with input as {"facts": {
		"representatives": 2,
		"applicant-hours": 1.5,
		"joined-a-committee": true,
		"came-to-a-meeting": true,
		"fee-paid": true,
		"form-completed": true,
		"agreement-signed": true,
	}}
	answer.allow == true
}

# Example: Three representatives
# The number of its designated representatives is 3,
# the volunteer hours it has done is 1.5 hours, it joined a committee,
# a representative attended a garden meeting, it paid the seasonal plot fee,
# its representatives completed the form, and its representatives agreed to the
# bylaws and rules.
# The answer should be no, because of (a).

# METADATA
# title: "Three representatives"
# custom:
#   example:
#     id: "three"
#     title: "Three representatives"
#     facts:
#       representatives: 3
#       "applicant-hours": 1.5
#       "joined-a-committee": true
#       "came-to-a-meeting": true
#       "fee-paid": true
#       "form-completed": true
#       "agreement-signed": true
#     expect: {allow: false, because: ["representatives"]}
test_three if {
	answer := policy.decision with input as {"facts": {
		"representatives": 3,
		"applicant-hours": 1.5,
		"joined-a-committee": true,
		"came-to-a-meeting": true,
		"fee-paid": true,
		"form-completed": true,
		"agreement-signed": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"representatives"}
}

# Example: No hours yet
# The number of its designated representatives is 2,
# the volunteer hours it has done is 0 hours, it joined a committee,
# a representative attended a garden meeting, it paid the seasonal plot fee,
# its representatives completed the form, and its representatives agreed to the
# bylaws and rules.
# The answer should be no, because of (b).

# METADATA
# title: "No hours yet"
# custom:
#   example:
#     id: "none"
#     title: "No hours yet"
#     facts:
#       representatives: 2
#       "applicant-hours": 0
#       "joined-a-committee": true
#       "came-to-a-meeting": true
#       "fee-paid": true
#       "form-completed": true
#       "agreement-signed": true
#     expect: {allow: false, because: ["hours"]}
test_none if {
	answer := policy.decision with input as {"facts": {
		"representatives": 2,
		"applicant-hours": 0,
		"joined-a-committee": true,
		"came-to-a-meeting": true,
		"fee-paid": true,
		"form-completed": true,
		"agreement-signed": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"hours"}
}

# Example: No representative at a meeting
# The number of its designated representatives is 2,
# the volunteer hours it has done is 1.5 hours, it joined a committee, none has,
# it paid the seasonal plot fee, its representatives completed the form,
# and its representatives agreed to the bylaws and rules.
# The answer should be no, because of (c).

# METADATA
# title: "No representative at a meeting"
# custom:
#   example:
#     id: "no-meeting"
#     title: "No representative at a meeting"
#     facts:
#       representatives: 2
#       "applicant-hours": 1.5
#       "joined-a-committee": true
#       "came-to-a-meeting": false
#       "fee-paid": true
#       "form-completed": true
#       "agreement-signed": true
#     expect: {allow: false, because: ["committee"]}
test_no_meeting if {
	answer := policy.decision with input as {"facts": {
		"representatives": 2,
		"applicant-hours": 1.5,
		"joined-a-committee": true,
		"came-to-a-meeting": false,
		"fee-paid": true,
		"form-completed": true,
		"agreement-signed": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"committee"}
}

# Example: The fee unpaid
# The number of its designated representatives is 2,
# the volunteer hours it has done is 1.5 hours, it joined a committee,
# a representative attended a garden meeting, it has not paid it,
# its representatives completed the form, and its representatives agreed to the
# bylaws and rules.
# The answer should be no, because of (d).

# METADATA
# title: "The fee unpaid"
# custom:
#   example:
#     id: "unpaid"
#     title: "The fee unpaid"
#     facts:
#       representatives: 2
#       "applicant-hours": 1.5
#       "joined-a-committee": true
#       "came-to-a-meeting": true
#       "fee-paid": false
#       "form-completed": true
#       "agreement-signed": true
#     expect: {allow: false, because: ["fee"]}
test_unpaid if {
	answer := policy.decision with input as {"facts": {
		"representatives": 2,
		"applicant-hours": 1.5,
		"joined-a-committee": true,
		"came-to-a-meeting": true,
		"fee-paid": false,
		"form-completed": true,
		"agreement-signed": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"fee"}
}

# What it allows in "A school’s garden club, every step done",
# nothing these documents follow refuses outright in the standard it answers.
test_school_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"representatives": 2,
			"applicant-hours": 1.5,
			"joined-a-committee": true,
			"came-to-a-meeting": true,
			"fee-paid": true,
			"form-completed": true,
			"agreement-signed": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["a-group-joining"].decision`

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
