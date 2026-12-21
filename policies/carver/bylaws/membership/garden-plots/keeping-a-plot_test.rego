# The examples of Keeping a plot, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["keeping-a-plot_test"]

import data.handbook.carver.policies["keeping-a-plot"] as policy
import data.org.fairgarden.operations.policies["resource-keeping"] as standard
import rego.v1

# Example: Tended all season
# It is tended, and its surroundings neat, the written notices they have had is
# 0, and the time since the second notice is 0 days.
# The answer should be yes.

# METADATA
# title: "Tended all season"
# custom:
#   example:
#     id: "tended"
#     title: "Tended all season"
#     facts: {"kept-up": true, notices: 0, "days-since-notice": 0}
#     expect: {allow: true}
test_tended if {
	answer := policy.decision with input as {"facts": {"kept-up": true, "notices": 0, "days-since-notice": 0}}
	answer.allow == true
}

# Example: Overgrown, one notice so far
# It is overgrown or untended, the written notices they have had is 1,
# and the time since the second notice is 3 days.
# The answer should be yes.

# METADATA
# title: "Overgrown, one notice so far"
# custom:
#   example:
#     id: "first-notice"
#     title: "Overgrown, one notice so far"
#     facts: {"kept-up": false, notices: 1, "days-since-notice": 3}
#     expect: {allow: true}
test_first_notice if {
	answer := policy.decision with input as {"facts": {"kept-up": false, "notices": 1, "days-since-notice": 3}}
	answer.allow == true
}

# Example: Overgrown, two notices, twelve days
# It is overgrown or untended, the written notices they have had is 2,
# and the time since the second notice is 12 days.
# The answer should be no.

# METADATA
# title: "Overgrown, two notices, twelve days"
# custom:
#   example:
#     id: "gone"
#     title: "Overgrown, two notices, twelve days"
#     facts: {"kept-up": false, notices: 2, "days-since-notice": 12}
#     expect: {allow: false, because: ["kept-up"]}
test_gone if {
	answer := policy.decision with input as {"facts": {"kept-up": false, "notices": 2, "days-since-notice": 12}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"kept-up"}
}

# What it allows in "Tended all season", nothing these documents follow refuses
# outright in the standard it answers.
test_tended_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"kept-up": true,
			"notices": 0,
			"days-since-notice": 0,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Overgrown, one notice so far",
# nothing these documents follow refuses outright in the standard it answers.
test_first_notice_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"kept-up": false,
			"notices": 1,
			"days-since-notice": 3,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["keeping-a-plot"].decision`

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
