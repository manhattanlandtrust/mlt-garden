# The examples of No stealing, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook.serenity.tests["no-stealing_test"]

import data.handbook.serenity.policies["no-stealing"] as policy
import rego.v1

# Example: Weeding on a Saturday
# It takes nothing that is not theirs.
# The answer should be yes.

# METADATA
# title: "Weeding on a Saturday"
# custom:
#   example:
#     id: "all-well"
#     title: "Weeding on a Saturday"
#     facts: {stealing: false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"stealing": false}}
	answer.allow == true
}

# Example: Picking a neighbor’s tomatoes
# It takes garden tools, vegetables or plants that are not theirs.
# The answer should be no.

# METADATA
# title: "Picking a neighbor’s tomatoes"
# custom:
#   example:
#     id: "not-stealing"
#     title: "Picking a neighbor’s tomatoes"
#     facts: {stealing: true}
#     expect: {allow: false, because: ["stealing"]}
test_not_stealing if {
	answer := policy.decision with input as {"facts": {"stealing": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"stealing"}
}
