# The examples of Suspending or removing a member, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["suspending-or-removing-a-member_test"]

import data.handbook.serenity.policies["suspending-or-removing-a-member"] as policy
import data.org.fairgarden.membership.policies.expulsion as standard
import rego.v1

# Example: A season of neglect, voted on
# The problem continued after the cure period, the number of members present is
# 12 (80%), the number of members is 15, the number of votes for it is 8
# (66.7%), the number of votes cast is 12, and a letter
# that the Executive Committee signed tells the member why.
# The answer should be yes.

# METADATA
# title: "A season of neglect, voted on"
# custom:
#   example:
#     id: "removed"
#     title: "A season of neglect, voted on"
#     facts:
#       "cure-period-over": true
#       "votes-for": 8
#       "votes-cast": 12
#       "members-present": 12
#       "voting-members": 15
#       "told-in-writing": true
#     expect: {allow: true}
test_removed if {
	answer := policy.decision with input as {"facts": {
		"cure-period-over": true,
		"members-present": 12,
		"voting-members": 15,
		"votes-for": 8,
		"votes-cast": 12,
		"told-in-writing": true,
	}}
	answer.allow == true
}

# Example: Still within the cure period
# The cure period is not over, the number of members present is 12 (80%),
# the number of members is 15, the number of votes for it is 8 (66.7%),
# the number of votes cast is 12, and a letter that the Executive Committee
# signed tells the member why.
# The answer should be no, because of (a).

# METADATA
# title: "Still within the cure period"
# custom:
#   example:
#     id: "still-curing"
#     title: "Still within the cure period"
#     facts:
#       "cure-period-over": false
#       "votes-for": 8
#       "votes-cast": 12
#       "members-present": 12
#       "voting-members": 15
#       "told-in-writing": true
#     expect: {allow: false, because: ["after-the-cure"]}
test_still_curing if {
	answer := policy.decision with input as {"facts": {
		"cure-period-over": false,
		"members-present": 12,
		"voting-members": 15,
		"votes-for": 8,
		"votes-cast": 12,
		"told-in-writing": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"after-the-cure"}
}

# Example: Nine of fifteen at the meeting
# The problem continued after the cure period, the number of members present is
# 9 (60%), the number of members is 15, the number of votes for it is 8 (88.9%),
# the number of votes cast is 9, and a letter that the Executive Committee
# signed tells the member why.
# The answer should be no, because of (b).

# METADATA
# title: "Nine of fifteen at the meeting"
# custom:
#   example:
#     id: "too-few"
#     title: "Nine of fifteen at the meeting"
#     facts:
#       "cure-period-over": true
#       "members-present": 9
#       "voting-members": 15
#       "votes-for": 8
#       "votes-cast": 9
#       "told-in-writing": true
#     expect: {allow: false, because: ["quorum"]}
test_too_few if {
	answer := policy.decision with input as {"facts": {
		"cure-period-over": true,
		"members-present": 9,
		"voting-members": 15,
		"votes-for": 8,
		"votes-cast": 9,
		"told-in-writing": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"quorum"}
}

# Example: Six for and six against
# The problem continued after the cure period, the number of members present is
# 12 (80%), the number of members is 15, the number of votes for it is 6 (50%),
# the number of votes cast is 12, and a letter that the Executive Committee
# signed tells the member why.
# The answer should be no, because of (c).

# METADATA
# title: "Six for and six against"
# custom:
#   example:
#     id: "tied"
#     title: "Six for and six against"
#     facts:
#       "cure-period-over": true
#       "votes-for": 6
#       "votes-cast": 12
#       "members-present": 12
#       "voting-members": 15
#       "told-in-writing": true
#     expect: {allow: false, because: ["majority"]}
test_tied if {
	answer := policy.decision with input as {"facts": {
		"cure-period-over": true,
		"members-present": 12,
		"voting-members": 15,
		"votes-for": 6,
		"votes-cast": 12,
		"told-in-writing": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"majority"}
}

# Example: Voted on, and nobody wrote to them
# The problem continued after the cure period, the number of members present is
# 12 (80%), the number of members is 15, the number of votes for it is 8
# (66.7%), the number of votes cast is 12, and no letter
# that the Executive Committee signed tells the member why.
# The answer should be no, because of (d).

# METADATA
# title: "Voted on, and nobody wrote to them"
# custom:
#   example:
#     id: "no-letter"
#     title: "Voted on, and nobody wrote to them"
#     facts:
#       "cure-period-over": true
#       "members-present": 12
#       "voting-members": 15
#       "votes-for": 8
#       "votes-cast": 12
#       "told-in-writing": false
#     expect: {allow: false, because: ["told"]}
test_no_letter if {
	answer := policy.decision with input as {"facts": {
		"cure-period-over": true,
		"members-present": 12,
		"voting-members": 15,
		"votes-for": 8,
		"votes-cast": 12,
		"told-in-writing": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"told"}
}

# What it allows in "A season of neglect, voted on",
# nothing these documents follow refuses outright in the standard it answers.
test_removed_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"cure-period-over": true,
			"members-present": 12,
			"voting-members": 15,
			"votes-for": 8,
			"votes-cast": 12,
			"told-in-writing": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["suspending-or-removing-a-member"].decision`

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
