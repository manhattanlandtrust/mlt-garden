# The examples of Who may vote, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook.serenity.tests["who-may-vote_test"]

import data.handbook.serenity.policies["who-may-vote"] as policy
import data.org.fairgarden.membership.policies.voting as standard
import rego.v1

# Example: A member at the June meeting
# They are a garden member, 18 or older, they are at the meeting,
# and they vote themselves.
# The answer should be yes.

# METADATA
# title: "A member at the June meeting"
# custom:
#   example:
#     id: "at-the-meeting"
#     title: "A member at the June meeting"
#     facts:
#       "voting-member": true
#       "at-the-meeting": true
#       "through-representative": false
#     expect: {allow: true}
test_at_the_meeting if {
	answer := policy.decision with input as {"facts": {
		"voting-member": true,
		"at-the-meeting": true,
		"through-representative": false,
	}}
	answer.allow == true
}

# Example: A volunteer
# They are not a garden member 18 or older, they are at the meeting,
# and they vote themselves.
# The answer should be no, because of (a).

# METADATA
# title: "A volunteer"
# custom:
#   example:
#     id: "volunteer"
#     title: "A volunteer"
#     facts:
#       "voting-member": false
#       "at-the-meeting": true
#       "through-representative": false
#     expect: {allow: false, because: ["member"]}
test_volunteer if {
	answer := policy.decision with input as {"facts": {
		"voting-member": false,
		"at-the-meeting": true,
		"through-representative": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"member"}
}

# Example: A proxy handed to a friend
# They are a garden member, 18 or older, they are not at the meeting,
# and they vote by proxy or absentee ballot.
# The answer should be no, because of (b).

# METADATA
# title: "A proxy handed to a friend"
# custom:
#   example:
#     id: "proxy"
#     title: "A proxy handed to a friend"
#     facts:
#       "voting-member": true
#       "at-the-meeting": false
#       "through-representative": true
#     expect: {allow: false, because: ["in-person"]}
test_proxy if {
	answer := policy.decision with input as {"facts": {
		"voting-member": true,
		"at-the-meeting": false,
		"through-representative": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-person"}
}

# What it allows in "A member at the June meeting",
# nothing these documents follow refuses outright in the standard it answers.
test_at_the_meeting_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"voting-member": true,
			"at-the-meeting": true,
			"through-representative": false,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["who-may-vote"].decision`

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
