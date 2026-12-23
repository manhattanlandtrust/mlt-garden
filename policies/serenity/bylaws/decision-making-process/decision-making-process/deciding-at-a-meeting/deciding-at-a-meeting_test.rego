# The examples of Deciding at a meeting, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["deciding-at-a-meeting_test"]

import data.handbook.serenity.policies["deciding-at-a-meeting"] as policy
import data.org.fairgarden.meetings.policies.deciding as standard
import rego.v1

# Example: New raised beds, eight votes of twelve
# The number of members present is 10 (66.7%), the number of members is 15,
# the number of votes for it is 8, and the number of votes against it is 4.
# The answer should be yes.

# METADATA
# title: "New raised beds, eight votes of twelve"
# custom:
#   example:
#     id: "new-beds"
#     title: "New raised beds, eight votes of twelve"
#     facts:
#       "members-present": 10
#       "voting-members": 15
#       "votes-for": 8
#       "votes-against": 4
#     expect: {allow: true}
test_new_beds if {
	answer := policy.decision with input as {"facts": {
		"members-present": 10,
		"voting-members": 15,
		"votes-for": 8,
		"votes-against": 4,
	}}
	answer.allow == true
}

# Example: Decided by email
# The number of members present is 0 (0%), the number of members is 15,
# the number of votes for it is 8, and the number of votes against it is 4.
# The answer should be no, because of (a).

# METADATA
# title: "Decided by email"
# custom:
#   example:
#     id: "by-email"
#     title: "Decided by email"
#     facts:
#       "members-present": 0
#       "voting-members": 15
#       "votes-for": 8
#       "votes-against": 4
#     expect: {allow: false, because: ["at-a-meeting"]}
test_by_email if {
	answer := policy.decision with input as {"facts": {
		"members-present": 0,
		"voting-members": 15,
		"votes-for": 8,
		"votes-against": 4,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"at-a-meeting"}
}

# Example: Six for and six against
# The number of members present is 10 (66.7%), the number of members is 15,
# the number of votes for it is 6, and the number of votes against it is 6.
# The answer should be no, because of (b).

# METADATA
# title: "Six for and six against"
# custom:
#   example:
#     id: "tied"
#     title: "Six for and six against"
#     facts:
#       "members-present": 10
#       "voting-members": 15
#       "votes-for": 6
#       "votes-against": 6
#     expect: {allow: false, because: ["majority"]}
test_tied if {
	answer := policy.decision with input as {"facts": {
		"members-present": 10,
		"voting-members": 15,
		"votes-for": 6,
		"votes-against": 6,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"majority"}
}

# What it allows in "New raised beds, eight votes of twelve",
# nothing these documents follow refuses outright in the standard it answers.
test_new_beds_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"members-present": 10,
			"voting-members": 15,
			"votes-for": 8,
			"votes-against": 4,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["deciding-at-a-meeting"].decision`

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
