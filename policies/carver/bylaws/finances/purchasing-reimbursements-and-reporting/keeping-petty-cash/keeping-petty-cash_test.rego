# The examples of Keeping petty cash, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["keeping-petty-cash_test"]

import data.handbook.carver.policies["keeping-petty-cash"] as policy
import data.org.fairgarden.finances.policies["petty-cash-fund"] as standard
import rego.v1

# Example: A $100 fund MLT approved
# MLT approved it and the size of the fund is $100.
# The answer should be yes.

# METADATA
# title: "A $100 fund MLT approved"
# custom:
#   example:
#     id: "hundred"
#     title: "A $100 fund MLT approved"
#     facts: {"petty-cash-approved": true, "fund-size": 100}
#     expect: {allow: true}
test_hundred if {
	answer := policy.decision with input as {"facts": {"petty-cash-approved": true, "fund-size": 100}}
	answer.allow == true
}

# Example: A $300 fund
# MLT approved it and the size of the fund is $300.
# The answer should be no.

# METADATA
# title: "A $300 fund"
# custom:
#   example:
#     id: "large"
#     title: "A $300 fund"
#     facts: {"petty-cash-approved": true, "fund-size": 300}
#     expect: {allow: false, because: ["approved"]}
test_large if {
	answer := policy.decision with input as {"facts": {"petty-cash-approved": true, "fund-size": 300}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# What it allows in "A $100 fund MLT approved", nothing these documents follow
# refuses outright in the standard it answers.
test_hundred_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"petty-cash-approved": true,
			"fund-size": 100,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["keeping-petty-cash"].decision`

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
