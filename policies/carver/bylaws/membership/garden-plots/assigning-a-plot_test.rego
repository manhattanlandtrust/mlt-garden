# The examples of Assigning a plot, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["assigning-a-plot_test"]

import data.handbook.carver.policies["assigning-a-plot"] as policy
import data.org.fairgarden.operations.policies["resource-allocation"] as standard
import rego.v1

# Example: A new member’s first plot
# They are a member, they are next in turn, the plots their household holds
# already is 0, they hold none yet, and it is May 15th or later.
# The answer should be yes.

# METADATA
# title: "A new member’s first plot"
# custom:
#   example:
#     id: "first-plot"
#     title: "A new member’s first plot"
#     facts:
#       "eligible-for-it": true
#       "next-in-line": true
#       "household-holds": 0
#       "holds-one-already": false
#       "second-requests-open": true
#     expect: {allow: true}
test_first_plot if {
	answer := policy.decision with input as {"facts": {
		"eligible-for-it": true,
		"next-in-line": true,
		"household-holds": 0,
		"holds-one-already": false,
		"second-requests-open": true,
	}}
	answer.allow == true
}

# Example: Others ahead on the waitlist
# They are a member, someone is ahead of them, the plots their household holds
# already is 0, they hold none yet, and it is May 15th or later.
# The answer should be no, because of (a).

# METADATA
# title: "Others ahead on the waitlist"
# custom:
#   example:
#     id: "behind"
#     title: "Others ahead on the waitlist"
#     facts:
#       "eligible-for-it": true
#       "next-in-line": false
#       "household-holds": 0
#       "holds-one-already": false
#       "second-requests-open": true
#     expect: {allow: false, because: ["in-turn"]}
test_behind if {
	answer := policy.decision with input as {"facts": {
		"eligible-for-it": true,
		"next-in-line": false,
		"household-holds": 0,
		"holds-one-already": false,
		"second-requests-open": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-turn"}
}

# Example: A third plot for one household
# They are a member, they are next in turn, the plots their household holds
# already is 2, they hold none yet, and it is May 15th or later.
# The answer should be no, because of (b).

# METADATA
# title: "A third plot for one household"
# custom:
#   example:
#     id: "third"
#     title: "A third plot for one household"
#     facts:
#       "eligible-for-it": true
#       "next-in-line": true
#       "household-holds": 2
#       "holds-one-already": false
#       "second-requests-open": true
#     expect: {allow: false, because: ["household"]}
test_third if {
	answer := policy.decision with input as {"facts": {
		"eligible-for-it": true,
		"next-in-line": true,
		"household-holds": 2,
		"holds-one-already": false,
		"second-requests-open": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"household"}
}

# Example: A second plot in April
# They are a member, they are next in turn, the plots their household holds
# already is 1, they hold a plot already, and it is before May 15th.
# The answer should be no, because of (c).

# METADATA
# title: "A second plot in April"
# custom:
#   example:
#     id: "early-second"
#     title: "A second plot in April"
#     facts:
#       "eligible-for-it": true
#       "next-in-line": true
#       "household-holds": 1
#       "holds-one-already": true
#       "second-requests-open": false
#     expect: {allow: false, because: ["second"]}
test_early_second if {
	answer := policy.decision with input as {"facts": {
		"eligible-for-it": true,
		"next-in-line": true,
		"household-holds": 1,
		"holds-one-already": true,
		"second-requests-open": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"second"}
}

# What it allows in "A new member’s first plot", nothing these documents follow
# refuses outright in the standard it answers.
test_first_plot_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"eligible-for-it": true,
			"next-in-line": true,
			"household-holds": 0,
			"holds-one-already": false,
			"second-requests-open": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["assigning-a-plot"].decision`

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
