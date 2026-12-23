# The examples of What the garden allows, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["what-the-garden-allows_test"]

import data.handbook.carver.policies["what-the-garden-allows"] as policy
import data.org.fairgarden.operations.policies["space-use"] as standard
import rego.v1

# Example: Weeding on a Sunday
# It is peaceful and neighborly, nobody smokes or vapes,
# and it involves no alcohol, drugs or illegal plants.
# The answer should be yes.

# METADATA
# title: "Weeding on a Sunday"
# custom:
#   example:
#     id: "weeding"
#     title: "Weeding on a Sunday"
#     facts: {neighborly: true, "smoke-free": true, sober: true}
#     expect: {allow: true}
test_weeding if {
	answer := policy.decision with input as {"facts": {"neighborly": true, "smoke-free": true, "sober": true}}
	answer.allow == true
}

# Example: Harassing a member
# It is harassment, nobody smokes or vapes, and it involves no alcohol,
# drugs or illegal plants.
# The answer should be no, because of (a).

# METADATA
# title: "Harassing a member"
# custom:
#   example:
#     id: "harassing"
#     title: "Harassing a member"
#     facts: {neighborly: false, "smoke-free": true, sober: true}
#     expect: {allow: false, because: ["neighborly"]}
test_harassing if {
	answer := policy.decision with input as {"facts": {"neighborly": false, "smoke-free": true, "sober": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"neighborly"}
}

# Example: Vaping by the gazebo
# It is peaceful and neighborly, someone smokes or vapes,
# and it involves no alcohol, drugs or illegal plants.
# The answer should be no, because of (b).

# METADATA
# title: "Vaping by the gazebo"
# custom:
#   example:
#     id: "vape"
#     title: "Vaping by the gazebo"
#     facts: {neighborly: true, "smoke-free": false, sober: true}
#     expect: {allow: false, because: ["smoke-free"]}
test_vape if {
	answer := policy.decision with input as {"facts": {"neighborly": true, "smoke-free": false, "sober": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"smoke-free"}
}

# Example: A beer at the picnic table
# It is peaceful and neighborly, nobody smokes or vapes,
# and it involves alcohol, drugs or an illegal plant.
# The answer should be no, because of (c).

# METADATA
# title: "A beer at the picnic table"
# custom:
#   example:
#     id: "beer"
#     title: "A beer at the picnic table"
#     facts: {neighborly: true, "smoke-free": true, sober: false}
#     expect: {allow: false, because: ["sober"]}
test_beer if {
	answer := policy.decision with input as {"facts": {"neighborly": true, "smoke-free": true, "sober": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"sober"}
}

# What it allows in "Weeding on a Sunday", nothing these documents follow
# refuses outright in the standard it answers.
test_weeding_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"neighborly": true,
			"smoke-free": true,
			"sober": true,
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
