# The examples of Rejoining after removal, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["rejoining-after-removal_test"]

import data.handbook.serenity.policies["rejoining-after-removal"] as policy
import data.org.fairgarden.membership.policies.readmission as standard
import rego.v1

# Example: The next spring, for a neglected bed
# It is the following season, or later and the problem allows it.
# The answer should be yes.

# METADATA
# title: "The next spring, for a neglected bed"
# custom:
#   example:
#     id: "spring"
#     title: "The next spring, for a neglected bed"
#     facts: {"next-season": true, "problem-allows": true}
#     expect: {allow: true}
test_spring if {
	answer := policy.decision with input as {"facts": {"next-season": true, "problem-allows": true}}
	answer.allow == true
}

# Example: The same season
# It is the same season and the problem allows it.
# The answer should be no, because of (a).

# METADATA
# title: "The same season"
# custom:
#   example:
#     id: "same-season"
#     title: "The same season"
#     facts: {"next-season": false, "problem-allows": true}
#     expect: {allow: false, because: ["next-season"]}
test_same_season if {
	answer := policy.decision with input as {"facts": {"next-season": false, "problem-allows": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"next-season"}
}

# Example: Removed for theft
# It is the following season, or later and the problem rules it out.
# The answer should be no, because of (b).

# METADATA
# title: "Removed for theft"
# custom:
#   example:
#     id: "theft"
#     title: "Removed for theft"
#     facts: {"next-season": true, "problem-allows": false}
#     expect: {allow: false, because: ["problem-allows"]}
test_theft if {
	answer := policy.decision with input as {"facts": {"next-season": true, "problem-allows": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"problem-allows"}
}

# What it allows in "The next spring, for a neglected bed",
# nothing these documents follow refuses outright in the standard it answers.
test_spring_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"next-season": true,
			"problem-allows": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["rejoining-after-removal"].decision`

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
