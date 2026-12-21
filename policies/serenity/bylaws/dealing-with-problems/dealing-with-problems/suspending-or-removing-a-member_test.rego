# The examples of Suspending or removing a member, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["suspending-or-removing-a-member_test"]

import data.handbook.serenity.policies["suspending-or-removing-a-member"] as policy
import data.org.fairgarden.membership.policies.expulsion as standard
import rego.v1

# Example: A season of neglect, voted on
# The problem continued after the cure period, the number of votes for it is 8
# (66.7%), and the number of votes cast is 12.
# The answer should be yes.

# METADATA
# title: "A season of neglect, voted on"
# custom:
#   example:
#     id: "removed"
#     title: "A season of neglect, voted on"
#     facts: {"cure-period-over": true, "votes-for": 8, "votes-cast": 12}
#     expect: {allow: true}
test_removed if {
	answer := policy.decision with input as {"facts": {"cure-period-over": true, "votes-for": 8, "votes-cast": 12}}
	answer.allow == true
}

# Example: Still within the cure period
# The cure period is not over, the number of votes for it is 8 (66.7%),
# and the number of votes cast is 12.
# The answer should be no, because of (a).

# METADATA
# title: "Still within the cure period"
# custom:
#   example:
#     id: "still-curing"
#     title: "Still within the cure period"
#     facts: {"cure-period-over": false, "votes-for": 8, "votes-cast": 12}
#     expect: {allow: false, because: ["after-the-cure"]}
test_still_curing if {
	answer := policy.decision with input as {"facts": {"cure-period-over": false, "votes-for": 8, "votes-cast": 12}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"after-the-cure"}
}

# Example: Six for and six against
# The problem continued after the cure period, the number of votes for it is 6
# (50%), and the number of votes cast is 12.
# The answer should be no, because of (b).

# METADATA
# title: "Six for and six against"
# custom:
#   example:
#     id: "tied"
#     title: "Six for and six against"
#     facts: {"cure-period-over": true, "votes-for": 6, "votes-cast": 12}
#     expect: {allow: false, because: ["majority"]}
test_tied if {
	answer := policy.decision with input as {"facts": {"cure-period-over": true, "votes-for": 6, "votes-cast": 12}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"majority"}
}

# What it allows in "A season of neglect, voted on",
# nothing these documents follow refuses outright in the standard it answers.
test_removed_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"cure-period-over": true,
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
