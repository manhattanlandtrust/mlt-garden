# The examples of No dumping, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook.serenity.tests["no-dumping_test"]

import data.handbook.serenity.policies["no-dumping"] as policy
import rego.v1

# Example: Weeding on a Saturday
# It leaves no trash.
# The answer should be yes.

# METADATA
# title: "Weeding on a Saturday"
# custom:
#   example:
#     id: "all-well"
#     title: "Weeding on a Saturday"
#     facts: {litter: false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"litter": false}}
	answer.allow == true
}

# Example: A bag of garbage over the fence
# It dumps trash or garbage.
# The answer should be no.

# METADATA
# title: "A bag of garbage over the fence"
# custom:
#   example:
#     id: "not-litter"
#     title: "A bag of garbage over the fence"
#     facts: {litter: true}
#     expect: {allow: false, because: ["litter"]}
test_not_litter if {
	answer := policy.decision with input as {"facts": {"litter": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"litter"}
}
