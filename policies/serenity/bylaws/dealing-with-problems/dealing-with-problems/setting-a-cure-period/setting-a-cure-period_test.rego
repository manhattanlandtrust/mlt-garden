# The examples of Setting a cure period, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["setting-a-cure-period_test"]

import data.handbook.serenity.policies["setting-a-cure-period"] as policy
import rego.v1

# Example: Three weeks for an untended bed, as the members decided
# The Garden Membership decided on it, for the nature of the problem.
# The answer should be yes.

# METADATA
# title: "Three weeks for an untended bed, as the members decided"
# custom:
#   example:
#     id: "all-well"
#     title: "Three weeks for an untended bed, as the members decided"
#     facts: {"set-by-the-members": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"set-by-the-members": true}}
	answer.allow == true
}

# Example: The President alone gives them a week
# Somebody else set it.
# The answer should be no.

# METADATA
# title: "The President alone gives them a week"
# custom:
#   example:
#     id: "not-set-by-the-members"
#     title: "The President alone gives them a week"
#     facts: {"set-by-the-members": false}
#     expect: {allow: false, because: ["set-by-the-members"]}
test_not_set_by_the_members if {
	answer := policy.decision with input as {"facts": {"set-by-the-members": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"set-by-the-members"}
}
