# The examples of Charging members, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["charging-members_test"]

import data.handbook.carver.policies["charging-members"] as policy
import data.org.fairgarden.events.policies["member-fees"] as standard
import rego.v1

# Example: $3 for seed packets, approved
# It covers only direct costs, and is disclosed, the Executive Committee
# approved it, it is nominal, and nobody is turned away.
# The answer should be yes.

# METADATA
# title: "$3 for seed packets, approved"
# custom:
#   example:
#     id: "materials"
#     title: "$3 for seed packets, approved"
#     facts:
#       "covers-direct-costs": true
#       "executive-approved": true
#       nominal: true
#       "excludes-for-inability": false
#     expect: {allow: true}
test_materials if {
	answer := policy.decision with input as {"facts": {
		"covers-direct-costs": true,
		"executive-approved": true,
		"nominal": true,
		"excludes-for-inability": false,
	}}
	answer.allow == true
}

# Example: A fee for a profit
# It is more than that, or undisclosed, the Executive Committee approved it,
# it is nominal, and nobody is turned away.
# The answer should be no, because of (a).

# METADATA
# title: "A fee for a profit"
# custom:
#   example:
#     id: "profit"
#     title: "A fee for a profit"
#     facts:
#       "covers-direct-costs": false
#       "executive-approved": true
#       nominal: true
#       "excludes-for-inability": false
#     expect: {allow: false, because: ["costs"]}
test_profit if {
	answer := policy.decision with input as {"facts": {
		"covers-direct-costs": false,
		"executive-approved": true,
		"nominal": true,
		"excludes-for-inability": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"costs"}
}

# Example: A member turned away
# It covers only direct costs, and is disclosed, the Executive Committee
# approved it, it is nominal, and a member who cannot pay is turned away.
# The answer should be no, because of (b).

# METADATA
# title: "A member turned away"
# custom:
#   example:
#     id: "turned-away"
#     title: "A member turned away"
#     facts:
#       "covers-direct-costs": true
#       "executive-approved": true
#       nominal: true
#       "excludes-for-inability": true
#     expect: {allow: false, because: ["nominal"]}
test_turned_away if {
	answer := policy.decision with input as {"facts": {
		"covers-direct-costs": true,
		"executive-approved": true,
		"nominal": true,
		"excludes-for-inability": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"nominal"}
}

# What it allows in "$3 for seed packets, approved",
# nothing these documents follow refuses outright in the standard it answers.
test_materials_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"covers-direct-costs": true,
			"executive-approved": true,
			"nominal": true,
			"excludes-for-inability": false,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["charging-members"].decision`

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
