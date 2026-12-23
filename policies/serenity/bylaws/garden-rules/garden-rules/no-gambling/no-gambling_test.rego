# The examples of No gambling, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook.serenity.tests["no-gambling_test"]

import data.handbook.serenity.policies["no-gambling"] as policy
import rego.v1

# Example: Weeding on a Saturday
# It is not gambling.
# The answer should be yes.

# METADATA
# title: "Weeding on a Saturday"
# custom:
#   example:
#     id: "all-well"
#     title: "Weeding on a Saturday"
#     facts: {gambling: false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"gambling": false}}
	answer.allow == true
}

# Example: A card game for money
# It is gambling.
# The answer should be no.

# METADATA
# title: "A card game for money"
# custom:
#   example:
#     id: "not-gambling"
#     title: "A card game for money"
#     facts: {gambling: true}
#     expect: {allow: false, because: ["gambling"]}
test_not_gambling if {
	answer := policy.decision with input as {"facts": {"gambling": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"gambling"}
}
