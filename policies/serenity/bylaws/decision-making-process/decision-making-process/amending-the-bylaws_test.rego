# The examples of Amending the by-laws, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["amending-the-bylaws_test"]

import data.handbook.serenity.policies["amending-the-bylaws"] as policy
import data.org.fairgarden.procedure.policies["amending-the-bylaws"] as standard
import rego.v1

# Example: A new rule, voted in by the members
# The number of members taking part is 10 (66.7%), the number of members is 15,
# the number of votes for it is 8 (66.7%), and the number of votes cast is 12.
# The answer should be yes.

# METADATA
# title: "A new rule, voted in by the members"
# custom:
#   example:
#     id: "new-rule"
#     title: "A new rule, voted in by the members"
#     facts:
#       "members-taking-part": 10
#       "voting-members": 15
#       "votes-for": 8
#       "votes-cast": 12
#     expect: {allow: true}
test_new_rule if {
	answer := policy.decision with input as {"facts": {
		"members-taking-part": 10,
		"voting-members": 15,
		"votes-for": 8,
		"votes-cast": 12,
	}}
	answer.allow == true
}

# Example: Five members on a rainy night
# The number of members taking part is 5 (33.3%), the number of members is 15,
# the number of votes for it is 8 (66.7%), and the number of votes cast is 12.
# The answer should be no, because of (a).

# METADATA
# title: "Five members on a rainy night"
# custom:
#   example:
#     id: "too-few"
#     title: "Five members on a rainy night"
#     facts:
#       "members-taking-part": 5
#       "voting-members": 15
#       "votes-for": 8
#       "votes-cast": 12
#     expect: {allow: false, because: ["at-a-meeting"]}
test_too_few if {
	answer := policy.decision with input as {"facts": {
		"members-taking-part": 5,
		"voting-members": 15,
		"votes-for": 8,
		"votes-cast": 12,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"at-a-meeting"}
}

# Example: Six for and six against
# The number of members taking part is 10 (66.7%), the number of members is 15,
# the number of votes for it is 6 (50%), and the number of votes cast is 12.
# The answer should be no, because of (b).

# METADATA
# title: "Six for and six against"
# custom:
#   example:
#     id: "tied"
#     title: "Six for and six against"
#     facts:
#       "members-taking-part": 10
#       "voting-members": 15
#       "votes-for": 6
#       "votes-cast": 12
#     expect: {allow: false, because: ["majority"]}
test_tied if {
	answer := policy.decision with input as {"facts": {
		"members-taking-part": 10,
		"voting-members": 15,
		"votes-for": 6,
		"votes-cast": 12,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"majority"}
}

# What it allows in "A new rule, voted in by the members",
# nothing these documents follow refuses outright in the standard it answers.
test_new_rule_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"members-taking-part": 10,
			"voting-members": 15,
			"votes-for": 8,
			"votes-cast": 12,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["amending-the-bylaws"].decision`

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
