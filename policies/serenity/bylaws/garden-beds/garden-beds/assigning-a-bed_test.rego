# The examples of Assigning a bed, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.serenity.tests["assigning-a-bed_test"]

import data.handbook.serenity.policies["assigning-a-bed"] as policy
import data.org.fairgarden.operations.policies["resource-allocation"] as standard
import rego.v1

# Example: A new member, a bed free
# They occupy no bed, they are not sharing it, and nobody is ahead of them on a
# waiting list.
# The answer should be yes.

# METADATA
# title: "A new member, a bed free"
# custom:
#   example:
#     id: "free-bed"
#     title: "A new member, a bed free"
#     facts:
#       "holds-one-already": false
#       "sharing-it": false
#       "next-in-line": true
#     expect: {allow: true}
test_free_bed if {
	answer := policy.decision with input as {"facts": {
		"holds-one-already": false,
		"sharing-it": false,
		"next-in-line": true,
	}}
	answer.allow == true
}

# Example: Sharing a friend’s bed
# They occupy a bed already, they are sharing it with the member who has it,
# and nobody is ahead of them on a waiting list.
# The answer should be yes.

# METADATA
# title: "Sharing a friend’s bed"
# custom:
#   example:
#     id: "sharing"
#     title: "Sharing a friend’s bed"
#     facts:
#       "holds-one-already": true
#       "sharing-it": true
#       "next-in-line": true
#     expect: {allow: true}
test_sharing if {
	answer := policy.decision with input as {"facts": {
		"holds-one-already": true,
		"sharing-it": true,
		"next-in-line": true,
	}}
	answer.allow == true
}

# Example: A second bed of their own
# They occupy a bed already, they are not sharing it,
# and nobody is ahead of them on a waiting list.
# The answer should be no, because of (a).

# METADATA
# title: "A second bed of their own"
# custom:
#   example:
#     id: "second"
#     title: "A second bed of their own"
#     facts:
#       "holds-one-already": true
#       "sharing-it": false
#       "next-in-line": true
#     expect: {allow: false, because: ["one"]}
test_second if {
	answer := policy.decision with input as {"facts": {
		"holds-one-already": true,
		"sharing-it": false,
		"next-in-line": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"one"}
}

# Example: A volunteer, with members waiting
# They occupy no bed, they are not sharing it, and someone is ahead of them.
# The answer should be no, because of (b).

# METADATA
# title: "A volunteer, with members waiting"
# custom:
#   example:
#     id: "behind"
#     title: "A volunteer, with members waiting"
#     facts:
#       "holds-one-already": false
#       "sharing-it": false
#       "next-in-line": false
#     expect: {allow: false, because: ["in-turn"]}
test_behind if {
	answer := policy.decision with input as {"facts": {
		"holds-one-already": false,
		"sharing-it": false,
		"next-in-line": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-turn"}
}

# What it allows in "A new member, a bed free", nothing these documents follow
# refuses outright in the standard it answers.
test_free_bed_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"holds-one-already": false,
			"sharing-it": false,
			"next-in-line": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Sharing a friend’s bed", nothing these documents follow
# refuses outright in the standard it answers.
test_sharing_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"holds-one-already": true,
			"sharing-it": true,
			"next-in-line": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["assigning-a-bed"].decision`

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
