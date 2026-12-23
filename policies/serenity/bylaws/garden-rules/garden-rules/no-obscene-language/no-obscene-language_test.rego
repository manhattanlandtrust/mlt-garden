# The examples of No obscene language, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.serenity.tests["no-obscene-language_test"]

import data.handbook.serenity.policies["no-obscene-language"] as policy
import rego.v1

# Example: Weeding on a Saturday
# Nobody uses obscene language.
# The answer should be yes.

# METADATA
# title: "Weeding on a Saturday"
# custom:
#   example:
#     id: "all-well"
#     title: "Weeding on a Saturday"
#     facts: {respectful: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"respectful": true}}
	answer.allow == true
}

# Example: Swearing at a neighbor
# Someone uses obscene language.
# The answer should be no.

# METADATA
# title: "Swearing at a neighbor"
# custom:
#   example:
#     id: "not-respectful"
#     title: "Swearing at a neighbor"
#     facts: {respectful: false}
#     expect: {allow: false, because: ["respectful"]}
test_not_respectful if {
	answer := policy.decision with input as {"facts": {"respectful": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"respectful"}
}
