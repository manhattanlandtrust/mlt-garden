# The examples of No harassment, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook.carver.tests["no-harassment_test"]

import data.handbook.carver.policies["no-harassment"] as policy
import rego.v1

# Example: Weeding on a Sunday
# It is peaceful and neighborly.
# The answer should be yes.

# METADATA
# title: "Weeding on a Sunday"
# custom:
#   example:
#     id: "all-well"
#     title: "Weeding on a Sunday"
#     facts: {respectful: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"respectful": true}}
	answer.allow == true
}

# Example: Harassing a member
# It is harassment.
# The answer should be no.

# METADATA
# title: "Harassing a member"
# custom:
#   example:
#     id: "not-respectful"
#     title: "Harassing a member"
#     facts: {respectful: false}
#     expect: {allow: false, because: ["respectful"]}
test_not_respectful if {
	answer := policy.decision with input as {"facts": {"respectful": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"respectful"}
}
