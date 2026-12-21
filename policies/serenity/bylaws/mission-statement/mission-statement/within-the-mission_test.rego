# The examples of Within the garden’s mission, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["within-the-mission_test"]

import data.handbook.serenity.policies["within-the-mission"] as policy
import data.org.fairgarden.procedure.policies.mission as standard
import rego.v1

# Example: Growing tomatoes
# What it is for is growing plants, flowers and vegetables.
# The answer should be yes.

# METADATA
# title: "Growing tomatoes"
# custom:
#   example:
#     id: "tomatoes"
#     title: "Growing tomatoes"
#     facts: {purpose: "growing"}
#     expect: {allow: true}
test_tomatoes if {
	answer := policy.decision with input as {"facts": {"purpose": "growing"}}
	answer.allow == true
}

# Example: A harvest festival for the block
# What it is for is a community event or cultural activity.
# The answer should be yes.

# METADATA
# title: "A harvest festival for the block"
# custom:
#   example:
#     id: "a-festival"
#     title: "A harvest festival for the block"
#     facts: {purpose: "community"}
#     expect: {allow: true}
test_a_festival if {
	answer := policy.decision with input as {"facts": {"purpose": "community"}}
	answer.allow == true
}

# Example: A private yard sale
# What it is for is something else.
# The answer should be no.

# METADATA
# title: "A private yard sale"
# custom:
#   example:
#     id: "a-private-sale"
#     title: "A private yard sale"
#     facts: {purpose: "other"}
#     expect: {allow: false, because: ["growing-and-gathering"]}
test_a_private_sale if {
	answer := policy.decision with input as {"facts": {"purpose": "other"}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"growing-and-gathering"}
}

# What it allows in "Growing tomatoes", nothing these documents follow refuses
# outright in the standard it answers.
test_tomatoes_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"purpose": "growing",
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A harvest festival for the block",
# nothing these documents follow refuses outright in the standard it answers.
test_a_festival_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"purpose": "community",
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["within-the-mission"].decision`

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
