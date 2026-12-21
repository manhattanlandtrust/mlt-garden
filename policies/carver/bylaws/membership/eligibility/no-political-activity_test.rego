# The examples of No political activity, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["no-political-activity_test"]

import data.handbook.carver.policies["no-political-activity"] as policy
import data.org.fairgarden.www.policies["political-activity"] as standard
import rego.v1

# Example: A weeding party
# It campaigns for nobody and it is nothing political.
# The answer should be yes.

# METADATA
# title: "A weeding party"
# custom:
#   example:
#     id: "weeding"
#     title: "A weeding party"
#     facts: {"for-or-against-a-candidate": false, "political-activity": false}
#     expect: {allow: true}
test_weeding if {
	answer := policy.decision with input as {"facts": {
		"for-or-against-a-candidate": false,
		"political-activity": false,
	}}
	answer.allow == true
}

# Example: Campaign flyers on the gazebo
# It campaigns for or against a candidate and it is nothing political.
# The answer should be no.

# METADATA
# title: "Campaign flyers on the gazebo"
# custom:
#   example:
#     id: "flyers"
#     title: "Campaign flyers on the gazebo"
#     facts: {"for-or-against-a-candidate": true, "political-activity": false}
#     expect: {allow: false, because: ["apolitical"]}
test_flyers if {
	answer := policy.decision with input as {"facts": {"for-or-against-a-candidate": true, "political-activity": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"apolitical"}
}

# Example: A rally for a cause
# It campaigns for nobody and it displays political signage or materials,
# or is organized political activity.
# The answer should be no.

# METADATA
# title: "A rally for a cause"
# custom:
#   example:
#     id: "rally"
#     title: "A rally for a cause"
#     facts: {"for-or-against-a-candidate": false, "political-activity": true}
#     expect: {allow: false, because: ["apolitical"]}
test_rally if {
	answer := policy.decision with input as {"facts": {"for-or-against-a-candidate": false, "political-activity": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"apolitical"}
}

# What it allows in "A weeding party", nothing these documents follow refuses
# outright in the standard it answers.
test_weeding_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"for-or-against-a-candidate": false,
			"political-activity": false,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["no-political-activity"].decision`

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
