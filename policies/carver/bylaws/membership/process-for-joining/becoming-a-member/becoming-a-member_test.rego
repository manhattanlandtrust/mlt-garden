# The examples of Becoming a member, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["becoming-a-member_test"]

import data.handbook.carver.policies["becoming-a-member"] as policy
import data.org.fairgarden.membership.policies.joining as standard
import rego.v1

# Example: Every step done
# The volunteer hours they have done is 1.5 hours, they joined a committee,
# they attended a garden meeting, they paid the seasonal plot fee,
# they completed the membership form, and they read and agreed to the bylaws
# and rules.
# The answer should be yes.

# METADATA
# title: "Every step done"
# custom:
#   example:
#     id: "joined"
#     title: "Every step done"
#     facts:
#       "applicant-hours": 1.5
#       "joined-a-committee": true
#       "came-to-a-meeting": true
#       "fee-paid": true
#       "form-completed": true
#       "agreement-signed": true
#     expect: {allow: true}
test_joined if {
	answer := policy.decision with input as {"facts": {
		"applicant-hours": 1.5,
		"joined-a-committee": true,
		"came-to-a-meeting": true,
		"fee-paid": true,
		"form-completed": true,
		"agreement-signed": true,
	}}
	answer.allow == true
}

# Example: Half an hour so far
# The volunteer hours they have done is 0.5 hours, they joined a committee,
# they attended a garden meeting, they paid the seasonal plot fee,
# they completed the membership form, and they read and agreed to the bylaws
# and rules.
# The answer should be no, because of (a).

# METADATA
# title: "Half an hour so far"
# custom:
#   example:
#     id: "half-hour"
#     title: "Half an hour so far"
#     facts:
#       "applicant-hours": 0.5
#       "joined-a-committee": true
#       "came-to-a-meeting": true
#       "fee-paid": true
#       "form-completed": true
#       "agreement-signed": true
#     expect: {allow: false, because: ["hours"]}
test_half_hour if {
	answer := policy.decision with input as {"facts": {
		"applicant-hours": 0.5,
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

# Example: On no committee
# The volunteer hours they have done is 1.5 hours, they are on no committee,
# they attended a garden meeting, they paid the seasonal plot fee,
# they completed the membership form, and they read and agreed to the bylaws
# and rules.
# The answer should be no, because of (b).

# METADATA
# title: "On no committee"
# custom:
#   example:
#     id: "no-committee"
#     title: "On no committee"
#     facts:
#       "applicant-hours": 1.5
#       "joined-a-committee": false
#       "came-to-a-meeting": true
#       "fee-paid": true
#       "form-completed": true
#       "agreement-signed": true
#     expect: {allow: false, because: ["committee"]}
test_no_committee if {
	answer := policy.decision with input as {"facts": {
		"applicant-hours": 1.5,
		"joined-a-committee": false,
		"came-to-a-meeting": true,
		"fee-paid": true,
		"form-completed": true,
		"agreement-signed": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"committee"}
}

# Example: Never at a meeting
# The volunteer hours they have done is 1.5 hours, they joined a committee,
# they have attended none, they paid the seasonal plot fee,
# they completed the membership form, and they read and agreed to the bylaws
# and rules.
# The answer should be no, because of (c).

# METADATA
# title: "Never at a meeting"
# custom:
#   example:
#     id: "no-meeting"
#     title: "Never at a meeting"
#     facts:
#       "applicant-hours": 1.5
#       "joined-a-committee": true
#       "came-to-a-meeting": false
#       "fee-paid": true
#       "form-completed": true
#       "agreement-signed": true
#     expect: {allow: false, because: ["meeting"]}
test_no_meeting if {
	answer := policy.decision with input as {"facts": {
		"applicant-hours": 1.5,
		"joined-a-committee": true,
		"came-to-a-meeting": false,
		"fee-paid": true,
		"form-completed": true,
		"agreement-signed": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"meeting"}
}

# Example: The fee unpaid
# The volunteer hours they have done is 1.5 hours, they joined a committee,
# they attended a garden meeting, they have not paid it,
# they completed the membership form, and they read and agreed to the bylaws
# and rules.
# The answer should be no, because of (d).

# METADATA
# title: "The fee unpaid"
# custom:
#   example:
#     id: "unpaid"
#     title: "The fee unpaid"
#     facts:
#       "applicant-hours": 1.5
#       "joined-a-committee": true
#       "came-to-a-meeting": true
#       "fee-paid": false
#       "form-completed": true
#       "agreement-signed": true
#     expect: {allow: false, because: ["fee"]}
test_unpaid if {
	answer := policy.decision with input as {"facts": {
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

# Example: No membership form
# The volunteer hours they have done is 1.5 hours, they joined a committee,
# they attended a garden meeting, they paid the seasonal plot fee,
# they have not completed it, and they read and agreed to the bylaws and rules.
# The answer should be no, because of (e).

# METADATA
# title: "No membership form"
# custom:
#   example:
#     id: "no-form"
#     title: "No membership form"
#     facts:
#       "applicant-hours": 1.5
#       "joined-a-committee": true
#       "came-to-a-meeting": true
#       "fee-paid": true
#       "form-completed": false
#       "agreement-signed": true
#     expect: {allow: false, because: ["form"]}
test_no_form if {
	answer := policy.decision with input as {"facts": {
		"applicant-hours": 1.5,
		"joined-a-committee": true,
		"came-to-a-meeting": true,
		"fee-paid": true,
		"form-completed": false,
		"agreement-signed": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"form"}
}

# What it allows in "Every step done", nothing these documents follow refuses
# outright in the standard it answers.
test_joined_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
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
own := `handbook.carver.policies["becoming-a-member"].decision`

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
