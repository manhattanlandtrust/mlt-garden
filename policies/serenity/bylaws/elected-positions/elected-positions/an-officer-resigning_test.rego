# The examples of An officer resigning, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["an-officer-resigning_test"]

import data.handbook.serenity.policies["an-officer-resigning"] as policy
import data.org.fairgarden.membership.policies.resignation as standard
import rego.v1

# Example: A letter, two weeks ahead
# They told the Executive Committee in writing, the notice they gave is 14 days,
# and nothing prevents it.
# The answer should be yes.

# METADATA
# title: "A letter, two weeks ahead"
# custom:
#   example:
#     id: "two-weeks"
#     title: "A letter, two weeks ahead"
#     facts:
#       "in-writing": true
#       "resignation-notice": 14
#       "circumstances-prevent": false
#     expect: {allow: true}
test_two_weeks if {
	answer := policy.decision with input as {"facts": {
		"in-writing": true,
		"resignation-notice": 14,
		"circumstances-prevent": false,
	}}
	answer.allow == true
}

# Example: Left without a word
# They did not write, the notice they gave is 14 days, and nothing prevents it.
# The answer should be no, because of (a).

# METADATA
# title: "Left without a word"
# custom:
#   example:
#     id: "by-text"
#     title: "Left without a word"
#     facts:
#       "in-writing": false
#       "resignation-notice": 14
#       "circumstances-prevent": false
#     expect: {allow: false, because: ["in-writing"]}
test_by_text if {
	answer := policy.decision with input as {"facts": {
		"in-writing": false,
		"resignation-notice": 14,
		"circumstances-prevent": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-writing"}
}

# Example: A sudden move, no notice possible
# They told the Executive Committee in writing, the notice they gave is 0 days,
# and the circumstances do not allow it.
# The answer should be yes.

# METADATA
# title: "A sudden move, no notice possible"
# custom:
#   example:
#     id: "sudden"
#     title: "A sudden move, no notice possible"
#     facts:
#       "in-writing": true
#       "resignation-notice": 0
#       "circumstances-prevent": true
#     expect: {allow: true}
test_sudden if {
	answer := policy.decision with input as {"facts": {
		"in-writing": true,
		"resignation-notice": 0,
		"circumstances-prevent": true,
	}}
	answer.allow == true
}

# Example: Two days’ notice, for no reason
# They told the Executive Committee in writing, the notice they gave is 2 days,
# and nothing prevents it.
# The answer should be no, because of (b).

# METADATA
# title: "Two days’ notice, for no reason"
# custom:
#   example:
#     id: "short"
#     title: "Two days’ notice, for no reason"
#     facts:
#       "in-writing": true
#       "resignation-notice": 2
#       "circumstances-prevent": false
#     expect: {allow: false, because: ["notice"]}
test_short if {
	answer := policy.decision with input as {"facts": {
		"in-writing": true,
		"resignation-notice": 2,
		"circumstances-prevent": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"notice"}
}

# What it allows in "A letter, two weeks ahead", nothing these documents follow
# refuses outright in the standard it answers.
test_two_weeks_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"in-writing": true,
			"resignation-notice": 14,
			"circumstances-prevent": false,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A sudden move, no notice possible",
# nothing these documents follow refuses outright in the standard it answers.
test_sudden_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"in-writing": true,
			"resignation-notice": 0,
			"circumstances-prevent": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["an-officer-resigning"].decision`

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
