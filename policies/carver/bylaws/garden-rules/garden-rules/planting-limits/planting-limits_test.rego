# The examples of Planting limits, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["planting-limits_test"]

import data.handbook.carver.policies["planting-limits"] as policy
import data.org.fairgarden.operations.policies["planting-limits"] as standard
import rego.v1

# Example: Beans in a plot
# It stays where it is planted, it is in a raised bed, what it is,
# and where is anything else, how tall it grows is 3 feet,
# it is an annual flower or vegetable, and it does not.
# The answer should be yes.

# METADATA
# title: "Beans in a plot"
# custom:
#   example:
#     id: "beans"
#     title: "Beans in a plot"
#     facts:
#       invasive: false
#       "in-raised-bed": true
#       "plant-kind": "something-else"
#       "plant-height": 3
#       annual: true
#       "changes-shared-beds": false
#     expect: {allow: true}
test_beans if {
	answer := policy.decision with input as {"facts": {
		"invasive": false,
		"in-raised-bed": true,
		"plant-kind": "something-else",
		"plant-height": 3,
		"annual": true,
		"changes-shared-beds": false,
	}}
	answer.allow == true
}

# Example: Mint in a raised bed
# It is invasive, as mint, a shrub or a tree, it is in a raised bed, what it is,
# and where is anything else, how tall it grows is 3 feet,
# it is an annual flower or vegetable, and it does not.
# The answer should be no, because of (a).

# METADATA
# title: "Mint in a raised bed"
# custom:
#   example:
#     id: "mint"
#     title: "Mint in a raised bed"
#     facts:
#       invasive: true
#       "in-raised-bed": true
#       "plant-kind": "something-else"
#       "plant-height": 3
#       annual: true
#       "changes-shared-beds": false
#     expect: {allow: false, because: ["raised-beds"]}
test_mint if {
	answer := policy.decision with input as {"facts": {
		"invasive": true,
		"in-raised-bed": true,
		"plant-kind": "something-else",
		"plant-height": 3,
		"annual": true,
		"changes-shared-beds": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"raised-beds"}
}

# Example: A six-foot tomato plant
# It stays where it is planted, it is in a raised bed, what it is,
# and where is anything else, how tall it grows is 6 feet,
# it is an annual flower or vegetable, and it does not.
# The answer should be yes.

# METADATA
# title: "A six-foot tomato plant"
# custom:
#   example:
#     id: "tomato"
#     title: "A six-foot tomato plant"
#     facts:
#       invasive: false
#       "in-raised-bed": true
#       "plant-kind": "something-else"
#       "plant-height": 6
#       annual: true
#       "changes-shared-beds": false
#     expect: {allow: true}
test_tomato if {
	answer := policy.decision with input as {"facts": {
		"invasive": false,
		"in-raised-bed": true,
		"plant-kind": "something-else",
		"plant-height": 6,
		"annual": true,
		"changes-shared-beds": false,
	}}
	answer.allow == true
}

# Example: A seven-foot sunflower in a plot
# It stays where it is planted, it is in a raised bed, what it is,
# and where is sunflowers in individual plots, how tall it grows is 7 feet,
# it is an annual flower or vegetable, and it does not.
# The answer should be no, because of (b).

# METADATA
# title: "A seven-foot sunflower in a plot"
# custom:
#   example:
#     id: "sunflower"
#     title: "A seven-foot sunflower in a plot"
#     facts:
#       invasive: false
#       "in-raised-bed": true
#       "plant-kind": "sunflowers-in-individual-plots"
#       "plant-height": 7
#       annual: true
#       "changes-shared-beds": false
#     expect: {allow: false, because: ["height-sunflowers-in-individual-plots"]}
test_sunflower if {
	answer := policy.decision with input as {"facts": {
		"invasive": false,
		"in-raised-bed": true,
		"plant-kind": "sunflowers-in-individual-plots",
		"plant-height": 7,
		"annual": true,
		"changes-shared-beds": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"height-sunflowers-in-individual-plots"}
}

# Example: A rosebush in a plot
# It stays where it is planted, it is somewhere else, what it is,
# and where is anything else, how tall it grows is 3 feet, it is a perennial,
# a shrub or a tree, and it does not.
# The answer should be no, because of (c).

# METADATA
# title: "A rosebush in a plot"
# custom:
#   example:
#     id: "rosebush"
#     title: "A rosebush in a plot"
#     facts:
#       invasive: false
#       "in-raised-bed": false
#       "plant-kind": "something-else"
#       "plant-height": 3
#       annual: false
#       "changes-shared-beds": false
#     expect: {allow: false, because: ["annuals"]}
test_rosebush if {
	answer := policy.decision with input as {"facts": {
		"invasive": false,
		"in-raised-bed": false,
		"plant-kind": "something-else",
		"plant-height": 3,
		"annual": false,
		"changes-shared-beds": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"annuals"}
}

# Example: Roses moved from a shared bed
# It stays where it is planted, it is in a raised bed, what it is,
# and where is anything else, how tall it grows is 3 feet,
# it is an annual flower or vegetable, and it changes a shared bed
# without approval.
# The answer should be no, because of (d).

# METADATA
# title: "Roses moved from a shared bed"
# custom:
#   example:
#     id: "moved"
#     title: "Roses moved from a shared bed"
#     facts:
#       invasive: false
#       "in-raised-bed": true
#       "plant-kind": "something-else"
#       "plant-height": 3
#       annual: true
#       "changes-shared-beds": true
#     expect: {allow: false, because: ["shared-beds"]}
test_moved if {
	answer := policy.decision with input as {"facts": {
		"invasive": false,
		"in-raised-bed": true,
		"plant-kind": "something-else",
		"plant-height": 3,
		"annual": true,
		"changes-shared-beds": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"shared-beds"}
}

# What it allows in "Beans in a plot", nothing these documents follow refuses
# outright in the standard it answers.
test_beans_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"invasive": false,
			"in-raised-bed": true,
			"plant-kind": "something-else",
			"plant-height": 3,
			"annual": true,
			"changes-shared-beds": false,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A six-foot tomato plant", nothing these documents follow
# refuses outright in the standard it answers.
test_tomato_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"invasive": false,
			"in-raised-bed": true,
			"plant-kind": "something-else",
			"plant-height": 6,
			"annual": true,
			"changes-shared-beds": false,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["planting-limits"].decision`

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
