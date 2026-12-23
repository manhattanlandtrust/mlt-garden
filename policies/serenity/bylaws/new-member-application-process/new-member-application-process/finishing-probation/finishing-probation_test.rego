# The examples of Finishing probation, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.serenity.tests["finishing-probation_test"]

import data.handbook.serenity.policies["finishing-probation"] as policy
import data.org.fairgarden.membership.policies["trial-membership"] as standard
import rego.v1

# Example: Six weeks, every meeting, voted in
# What they are joining as is a member, the time since their probation began is
# 6 weeks, they kept the guidelines members keep,
# and the members voted to accept them.
# The answer should be yes.

# METADATA
# title: "Six weeks, every meeting, voted in"
# custom:
#   example:
#     id: "accepted"
#     title: "Six weeks, every meeting, voted in"
#     facts:
#       "joining-as": "member"
#       "weeks-on-trial": 6
#       "kept-the-guidelines": true
#       "members-approved": true
#     expect: {allow: true}
test_accepted if {
	answer := policy.decision with input as {"facts": {
		"joining-as": "member",
		"weeks-on-trial": 6,
		"kept-the-guidelines": true,
		"members-approved": true,
	}}
	answer.allow == true
}

# Example: A volunteer, four weeks in
# What they are joining as is a volunteer, the time since their probation began
# is 4 weeks, they kept the guidelines members keep,
# and the members voted to accept them.
# The answer should be yes.

# METADATA
# title: "A volunteer, four weeks in"
# custom:
#   example:
#     id: "volunteer"
#     title: "A volunteer, four weeks in"
#     facts:
#       "joining-as": "volunteer"
#       "weeks-on-trial": 4
#       "kept-the-guidelines": true
#       "members-approved": true
#     expect: {allow: true}
test_volunteer if {
	answer := policy.decision with input as {"facts": {
		"joining-as": "volunteer",
		"weeks-on-trial": 4,
		"kept-the-guidelines": true,
		"members-approved": true,
	}}
	answer.allow == true
}

# Example: A prospective member, four weeks in
# What they are joining as is a member, the time since their probation began is
# 4 weeks, they kept the guidelines members keep,
# and the members voted to accept them.
# The answer should be no, because of (a).

# METADATA
# title: "A prospective member, four weeks in"
# custom:
#   example:
#     id: "four-weeks"
#     title: "A prospective member, four weeks in"
#     facts:
#       "joining-as": "member"
#       "weeks-on-trial": 4
#       "kept-the-guidelines": true
#       "members-approved": true
#     expect: {allow: false, because: ["long-enough"]}
test_four_weeks if {
	answer := policy.decision with input as {"facts": {
		"joining-as": "member",
		"weeks-on-trial": 4,
		"kept-the-guidelines": true,
		"members-approved": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"long-enough"}
}

# Example: A volunteer, two weeks in
# What they are joining as is a volunteer, the time since their probation began
# is 2 weeks, they kept the guidelines members keep,
# and the members voted to accept them.
# The answer should be no, because of (b).

# METADATA
# title: "A volunteer, two weeks in"
# custom:
#   example:
#     id: "two-weeks"
#     title: "A volunteer, two weeks in"
#     facts:
#       "joining-as": "volunteer"
#       "weeks-on-trial": 2
#       "kept-the-guidelines": true
#       "members-approved": true
#     expect: {allow: false, because: ["volunteer-long-enough"]}
test_two_weeks if {
	answer := policy.decision with input as {"facts": {
		"joining-as": "volunteer",
		"weeks-on-trial": 2,
		"kept-the-guidelines": true,
		"members-approved": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"volunteer-long-enough"}
}

# Example: Missed every meeting
# What they are joining as is a member, the time since their probation began is
# 6 weeks, they did not keep them, and the members voted to accept them.
# The answer should be no, because of (c).

# METADATA
# title: "Missed every meeting"
# custom:
#   example:
#     id: "missed"
#     title: "Missed every meeting"
#     facts:
#       "joining-as": "member"
#       "weeks-on-trial": 6
#       "kept-the-guidelines": false
#       "members-approved": true
#     expect: {allow: false, because: ["kept-the-rules"]}
test_missed if {
	answer := policy.decision with input as {"facts": {
		"joining-as": "member",
		"weeks-on-trial": 6,
		"kept-the-guidelines": false,
		"members-approved": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"kept-the-rules"}
}

# Example: Voted down
# What they are joining as is a member, the time since their probation began is
# 6 weeks, they kept the guidelines members keep,
# and the members did not vote to accept them.
# The answer should be no, because of (d).

# METADATA
# title: "Voted down"
# custom:
#   example:
#     id: "rejected"
#     title: "Voted down"
#     facts:
#       "joining-as": "member"
#       "weeks-on-trial": 6
#       "kept-the-guidelines": true
#       "members-approved": false
#     expect: {allow: false, because: ["voted"]}
test_rejected if {
	answer := policy.decision with input as {"facts": {
		"joining-as": "member",
		"weeks-on-trial": 6,
		"kept-the-guidelines": true,
		"members-approved": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"voted"}
}

# What it allows in "Six weeks, every meeting, voted in",
# nothing these documents follow refuses outright in the standard it answers.
test_accepted_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"joining-as": "member",
			"weeks-on-trial": 6,
			"kept-the-guidelines": true,
			"members-approved": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A volunteer, four weeks in",
# nothing these documents follow refuses outright in the standard it answers.
test_volunteer_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"joining-as": "volunteer",
			"weeks-on-trial": 4,
			"kept-the-guidelines": true,
			"members-approved": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["finishing-probation"].decision`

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
