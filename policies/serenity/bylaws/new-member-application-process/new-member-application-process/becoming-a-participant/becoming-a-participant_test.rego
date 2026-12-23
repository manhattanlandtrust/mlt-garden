# The examples of Becoming a participant, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["becoming-a-participant_test"]

import data.handbook.serenity.policies["becoming-a-participant"] as policy
import data.org.fairgarden.membership.policies.joining as standard
import rego.v1

# Example: Applied, accepted, and met the committee
# The Executive Committee reviewed their application,
# the members passed a motion to accept them, and the Executive Committee met
# them and went over the by-laws.
# The answer should be yes.

# METADATA
# title: "Applied, accepted, and met the committee"
# custom:
#   example:
#     id: "accepted"
#     title: "Applied, accepted, and met the committee"
#     facts:
#       "application-reviewed": true
#       "welcomed-at-a-meeting": true
#       "went-to-orientation": true
#     expect: {allow: true}
test_accepted if {
	answer := policy.decision with input as {"facts": {
		"application-reviewed": true,
		"welcomed-at-a-meeting": true,
		"went-to-orientation": true,
	}}
	answer.allow == true
}

# Example: Asked, but never filled out the form
# Their application has not been reviewed, the members passed a motion to accept
# them, and the Executive Committee met them and went over the by-laws.
# The answer should be no, because of (a).

# METADATA
# title: "Asked, but never filled out the form"
# custom:
#   example:
#     id: "no-form"
#     title: "Asked, but never filled out the form"
#     facts:
#       "application-reviewed": false
#       "welcomed-at-a-meeting": true
#       "went-to-orientation": true
#     expect: {allow: false, because: ["applied"]}
test_no_form if {
	answer := policy.decision with input as {"facts": {
		"application-reviewed": false,
		"welcomed-at-a-meeting": true,
		"went-to-orientation": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"applied"}
}

# Example: Not yet put to the members
# The Executive Committee reviewed their application,
# the members have not accepted them, and the Executive Committee met them
# and went over the by-laws.
# The answer should be no, because of (b).

# METADATA
# title: "Not yet put to the members"
# custom:
#   example:
#     id: "not-yet"
#     title: "Not yet put to the members"
#     facts:
#       "application-reviewed": true
#       "welcomed-at-a-meeting": false
#       "went-to-orientation": true
#     expect: {allow: false, because: ["accepted"]}
test_not_yet if {
	answer := policy.decision with input as {"facts": {
		"application-reviewed": true,
		"welcomed-at-a-meeting": false,
		"went-to-orientation": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"accepted"}
}

# Example: Nobody has met them yet
# The Executive Committee reviewed their application,
# the members passed a motion to accept them, and nobody has gone over the
# by-laws with them.
# The answer should be no, because of (c).

# METADATA
# title: "Nobody has met them yet"
# custom:
#   example:
#     id: "unmet"
#     title: "Nobody has met them yet"
#     facts:
#       "application-reviewed": true
#       "welcomed-at-a-meeting": true
#       "went-to-orientation": false
#     expect: {allow: false, because: ["met"]}
test_unmet if {
	answer := policy.decision with input as {"facts": {
		"application-reviewed": true,
		"welcomed-at-a-meeting": true,
		"went-to-orientation": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"met"}
}

# What it allows in "Applied, accepted, and met the committee",
# nothing these documents follow refuses outright in the standard it answers.
test_accepted_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"application-reviewed": true,
			"welcomed-at-a-meeting": true,
			"went-to-orientation": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["becoming-a-participant"].decision`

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
