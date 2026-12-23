# The examples of A ticketed event, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["a-ticketed-event_test"]

import data.handbook.carver.policies["a-ticketed-event"] as policy
import rego.v1

# Example: A theater company’s evening, its prices and proceeds written down
# It discloses the public ticket price, it discloses the access
# or discount members get, and it discloses how the proceeds are used
# or distributed.
# The answer should be yes.

# METADATA
# title: "A theater company’s evening, its prices and proceeds written down"
# custom:
#   example:
#     id: "all-well"
#     title: "A theater company’s evening, its prices and proceeds written down"
#     facts:
#       "discloses-the-price": true
#       "discloses-members-access": true
#       "discloses-the-proceeds": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"discloses-the-price": true,
		"discloses-members-access": true,
		"discloses-the-proceeds": true,
	}}
	answer.allow == true
}

# Example: A price to be announced
# It does not, it discloses the access or discount members get,
# and it discloses how the proceeds are used or distributed.
# The answer should be no, because of (a).

# METADATA
# title: "A price to be announced"
# custom:
#   example:
#     id: "not-discloses-the-price"
#     title: "A price to be announced"
#     facts:
#       "discloses-the-price": false
#       "discloses-members-access": true
#       "discloses-the-proceeds": true
#     expect: {allow: false, because: ["discloses-the-price"]}
test_not_discloses_the_price if {
	answer := policy.decision with input as {"facts": {
		"discloses-the-price": false,
		"discloses-members-access": true,
		"discloses-the-proceeds": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"discloses-the-price"}
}

# Example: Nothing on what members pay
# It discloses the public ticket price, it does not,
# and it discloses how the proceeds are used or distributed.
# The answer should be no, because of (b).

# METADATA
# title: "Nothing on what members pay"
# custom:
#   example:
#     id: "not-discloses-members-access"
#     title: "Nothing on what members pay"
#     facts:
#       "discloses-the-price": true
#       "discloses-members-access": false
#       "discloses-the-proceeds": true
#     expect: {allow: false, because: ["discloses-members-access"]}
test_not_discloses_members_access if {
	answer := policy.decision with input as {"facts": {
		"discloses-the-price": true,
		"discloses-members-access": false,
		"discloses-the-proceeds": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"discloses-members-access"}
}

# Example: No word of who keeps the proceeds
# It discloses the public ticket price, it discloses the access
# or discount members get, and it does not.
# The answer should be no, because of (c).

# METADATA
# title: "No word of who keeps the proceeds"
# custom:
#   example:
#     id: "not-discloses-the-proceeds"
#     title: "No word of who keeps the proceeds"
#     facts:
#       "discloses-the-price": true
#       "discloses-members-access": true
#       "discloses-the-proceeds": false
#     expect: {allow: false, because: ["discloses-the-proceeds"]}
test_not_discloses_the_proceeds if {
	answer := policy.decision with input as {"facts": {
		"discloses-the-price": true,
		"discloses-members-access": true,
		"discloses-the-proceeds": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"discloses-the-proceeds"}
}
