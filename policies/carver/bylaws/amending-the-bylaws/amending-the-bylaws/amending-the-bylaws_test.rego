# The examples of Amending the bylaws, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.carver.tests["amending-the-bylaws_test"]

import data.handbook.carver.policies["amending-the-bylaws"] as policy
import data.org.fairgarden.procedure.policies["amending-the-bylaws"] as standard
import rego.v1

# Example: Written, reviewed, noticed, and passed
# It was submitted in writing to Garden Leadership,
# Garden Leadership reviewed it, the notice members had is 14 days,
# the number of votes for it is 8 (66.7%), and the number of active members in
# good standing present, or returning a written ballot is 12.
# The answer should be yes.

# METADATA
# title: "Written, reviewed, noticed, and passed"
# custom:
#   example:
#     id: "noticed"
#     title: "Written, reviewed, noticed, and passed"
#     facts:
#       "proposed-in-writing": true
#       "leadership-reviewed": true
#       "change-notice": 14
#       "votes-for": 8
#       "members-taking-part": 12
#     expect: {allow: true}
test_noticed if {
	answer := policy.decision with input as {"facts": {
		"proposed-in-writing": true,
		"leadership-reviewed": true,
		"change-notice": 14,
		"votes-for": 8,
		"members-taking-part": 12,
	}}
	answer.allow == true
}

# Example: Proposed aloud at a meeting
# It was not, Garden Leadership reviewed it, the notice members had is 14 days,
# the number of votes for it is 8 (66.7%), and the number of active members in
# good standing present, or returning a written ballot is 12.
# The answer should be no, because of (a).

# METADATA
# title: "Proposed aloud at a meeting"
# custom:
#   example:
#     id: "aloud"
#     title: "Proposed aloud at a meeting"
#     facts:
#       "proposed-in-writing": false
#       "leadership-reviewed": true
#       "change-notice": 14
#       "votes-for": 8
#       "members-taking-part": 12
#     expect: {allow: false, because: ["in-writing"]}
test_aloud if {
	answer := policy.decision with input as {"facts": {
		"proposed-in-writing": false,
		"leadership-reviewed": true,
		"change-notice": 14,
		"votes-for": 8,
		"members-taking-part": 12,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-writing"}
}

# Example: A week’s notice
# It was submitted in writing to Garden Leadership,
# Garden Leadership reviewed it, the notice members had is 7 days,
# the number of votes for it is 8 (66.7%), and the number of active members in
# good standing present, or returning a written ballot is 12.
# The answer should be no, because of (b).

# METADATA
# title: "A week’s notice"
# custom:
#   example:
#     id: "a-week"
#     title: "A week’s notice"
#     facts:
#       "proposed-in-writing": true
#       "leadership-reviewed": true
#       "change-notice": 7
#       "votes-for": 8
#       "members-taking-part": 12
#     expect: {allow: false, because: ["notice"]}
test_a_week if {
	answer := policy.decision with input as {"facts": {
		"proposed-in-writing": true,
		"leadership-reviewed": true,
		"change-notice": 7,
		"votes-for": 8,
		"members-taking-part": 12,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"notice"}
}

# Example: Seven for, five against, two of the fourteen there not voting
# It was submitted in writing to Garden Leadership,
# Garden Leadership reviewed it, the notice members had is 14 days,
# the number of votes for it is 7 (50%), and the number of active members in
# good standing present, or returning a written ballot is 14.
# The answer should be no, because of (c).

# METADATA
# title: "Seven for, five against, two of the fourteen there not voting"
# custom:
#   example:
#     id: "abstaining"
#     title: "Seven for, five against, two of the fourteen there not voting"
#     facts:
#       "proposed-in-writing": true
#       "leadership-reviewed": true
#       "change-notice": 14
#       "votes-for": 7
#       "members-taking-part": 14
#     expect: {allow: false, because: ["majority"]}
test_abstaining if {
	answer := policy.decision with input as {"facts": {
		"proposed-in-writing": true,
		"leadership-reviewed": true,
		"change-notice": 14,
		"votes-for": 7,
		"members-taking-part": 14,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"majority"}
}

# What it allows in "Written, reviewed, noticed, and passed",
# nothing these documents follow refuses outright in the standard it answers.
test_noticed_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"proposed-in-writing": true,
			"leadership-reviewed": true,
			"change-notice": 14,
			"votes-for": 8,
			"members-taking-part": 12,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["amending-the-bylaws"].decision`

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
