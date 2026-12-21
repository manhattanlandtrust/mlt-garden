# The examples of Giving away produce, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.carver.tests["giving-away-produce_test"]

import data.handbook.carver.policies["giving-away-produce"] as policy
import data.org.fairgarden.operations.policies.produce as standard
import rego.v1

# Example: A handful of herbs
# The items given away is 3, nobody approved it, it is not reserved,
# and it was grown in the garden.
# The answer should be yes.

# METADATA
# title: "A handful of herbs"
# custom:
#   example:
#     id: "handful"
#     title: "A handful of herbs"
#     facts:
#       "produce-items": 3
#       "members-voted": false
#       reserved: false
#       "grown-here": true
#     expect: {allow: true}
test_handful if {
	answer := policy.decision with input as {"facts": {
		"produce-items": 3,
		"members-voted": false,
		"reserved": false,
		"grown-here": true,
	}}
	answer.allow == true
}

# Example: A crate for the block, approved
# The items given away is 30, the membership, or the Executive Committee for
# perishables, approved it, it is not reserved, and it was grown in the garden.
# The answer should be yes.

# METADATA
# title: "A crate for the block, approved"
# custom:
#   example:
#     id: "giveaway"
#     title: "A crate for the block, approved"
#     facts:
#       "produce-items": 30
#       "members-voted": true
#       reserved: false
#       "grown-here": true
#     expect: {allow: true}
test_giveaway if {
	answer := policy.decision with input as {"facts": {
		"produce-items": 30,
		"members-voted": true,
		"reserved": false,
		"grown-here": true,
	}}
	answer.allow == true
}

# Example: A crate of tomatoes, unapproved
# The items given away is 30, nobody approved it, it is not reserved,
# and it was grown in the garden.
# The answer should be no, because of (a).

# METADATA
# title: "A crate of tomatoes, unapproved"
# custom:
#   example:
#     id: "crate"
#     title: "A crate of tomatoes, unapproved"
#     facts:
#       "produce-items": 30
#       "members-voted": false
#       reserved: false
#       "grown-here": true
#     expect: {allow: false, because: ["small"]}
test_crate if {
	answer := policy.decision with input as {"facts": {
		"produce-items": 30,
		"members-voted": false,
		"reserved": false,
		"grown-here": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"small"}
}

# Example: The squash saved for the harvest fair
# The items given away is 3, nobody approved it, it is reserved for an approved
# purpose, and it was grown in the garden.
# The answer should be no, because of (b).

# METADATA
# title: "The squash saved for the harvest fair"
# custom:
#   example:
#     id: "reserved"
#     title: "The squash saved for the harvest fair"
#     facts:
#       "produce-items": 3
#       "members-voted": false
#       reserved: true
#       "grown-here": true
#     expect: {allow: false, because: ["not-reserved"]}
test_reserved if {
	answer := policy.decision with input as {"facts": {
		"produce-items": 3,
		"members-voted": false,
		"reserved": true,
		"grown-here": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"not-reserved"}
}

# Example: Bags of groceries from a store
# The items given away is 3, nobody approved it, it is not reserved,
# and it came from outside.
# The answer should be no, because of (c).

# METADATA
# title: "Bags of groceries from a store"
# custom:
#   example:
#     id: "groceries"
#     title: "Bags of groceries from a store"
#     facts:
#       "produce-items": 3
#       "members-voted": false
#       reserved: false
#       "grown-here": false
#     expect: {allow: false, because: ["grown-here"]}
test_groceries if {
	answer := policy.decision with input as {"facts": {
		"produce-items": 3,
		"members-voted": false,
		"reserved": false,
		"grown-here": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"grown-here"}
}

# What it allows in "A handful of herbs", nothing these documents follow refuses
# outright in the standard it answers.
test_handful_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"produce-items": 3,
			"members-voted": false,
			"reserved": false,
			"grown-here": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A crate for the block, approved",
# nothing these documents follow refuses outright in the standard it answers.
test_giveaway_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"produce-items": 30,
			"members-voted": true,
			"reserved": false,
			"grown-here": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["giving-away-produce"].decision`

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
