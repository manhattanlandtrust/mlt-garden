# The examples of What the garden allows, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["what-the-garden-allows_test"]

import data.handbook.carver.policies["what-the-garden-allows"] as policy
import data.org.fairgarden.operations.policies["space-use"] as standard
import rego.v1

# Example: Weeding on a Sunday
# It is peaceful and neighborly, it is not, it involves none,
# and it involves neither.
# The answer should be yes.

# METADATA
# title: "Weeding on a Sunday"
# custom:
#   example:
#     id: "weeding"
#     title: "Weeding on a Sunday"
#     facts:
#       respectful: true
#       smoking: false
#       alcohol: false
#       "illegal-or-nuisance": false
#     expect: {allow: true}
test_weeding if {
	answer := policy.decision with input as {"facts": {
		"respectful": true,
		"smoking": false,
		"alcohol": false,
		"illegal-or-nuisance": false,
	}}
	answer.allow == true
}

# Example: Harassing a member
# It is harassment, it is not, it involves none, and it involves neither.
# The answer should be no, because of (a).

# METADATA
# title: "Harassing a member"
# custom:
#   example:
#     id: "harassing"
#     title: "Harassing a member"
#     facts:
#       respectful: false
#       smoking: false
#       alcohol: false
#       "illegal-or-nuisance": false
#     expect: {allow: false, because: ["kind"]}
test_harassing if {
	answer := policy.decision with input as {"facts": {
		"respectful": false,
		"smoking": false,
		"alcohol": false,
		"illegal-or-nuisance": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"kind"}
}

# Example: Vaping by the gazebo
# It is peaceful and neighborly, it is smoking or vaping, it involves none,
# and it involves neither.
# The answer should be no, because of (b).

# METADATA
# title: "Vaping by the gazebo"
# custom:
#   example:
#     id: "vape"
#     title: "Vaping by the gazebo"
#     facts:
#       respectful: true
#       smoking: true
#       alcohol: false
#       "illegal-or-nuisance": false
#     expect: {allow: false, because: ["smoke-free"]}
test_vape if {
	answer := policy.decision with input as {"facts": {
		"respectful": true,
		"smoking": true,
		"alcohol": false,
		"illegal-or-nuisance": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"smoke-free"}
}

# Example: A beer at the picnic table
# It is peaceful and neighborly, it is not, it involves alcohol,
# and it involves neither.
# The answer should be no, because of (b).

# METADATA
# title: "A beer at the picnic table"
# custom:
#   example:
#     id: "beer"
#     title: "A beer at the picnic table"
#     facts:
#       respectful: true
#       smoking: false
#       alcohol: true
#       "illegal-or-nuisance": false
#     expect: {allow: false, because: ["smoke-free"]}
test_beer if {
	answer := policy.decision with input as {"facts": {
		"respectful": true,
		"smoking": false,
		"alcohol": true,
		"illegal-or-nuisance": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"smoke-free"}
}

# What it allows in "Weeding on a Sunday", nothing these documents follow
# refuses outright in the standard it answers.
test_weeding_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"respectful": true,
			"smoking": false,
			"alcohol": false,
			"illegal-or-nuisance": false,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["what-the-garden-allows"].decision`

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
