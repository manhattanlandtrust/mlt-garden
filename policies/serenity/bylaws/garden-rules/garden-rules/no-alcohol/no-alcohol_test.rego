# The examples of No alcohol, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook.serenity.tests["no-alcohol_test"]

import data.handbook.serenity.policies["no-alcohol"] as policy
import rego.v1

# Example: Weeding on a Saturday
# It involves no alcoholic beverages.
# The answer should be yes.

# METADATA
# title: "Weeding on a Saturday"
# custom:
#   example:
#     id: "all-well"
#     title: "Weeding on a Saturday"
#     facts: {alcohol: false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"alcohol": false}}
	answer.allow == true
}

# Example: A beer on the bench
# It involves alcoholic beverages.
# The answer should be no.

# METADATA
# title: "A beer on the bench"
# custom:
#   example:
#     id: "not-alcohol"
#     title: "A beer on the bench"
#     facts: {alcohol: true}
#     expect: {allow: false, because: ["alcohol"]}
test_not_alcohol if {
	answer := policy.decision with input as {"facts": {"alcohol": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"alcohol"}
}
