# The examples of No smoking, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook.carver.tests["no-smoking_test"]

import data.handbook.carver.policies["no-smoking"] as policy
import rego.v1

# Example: Weeding on a Sunday
# It is not smoking or vaping.
# The answer should be yes.

# METADATA
# title: "Weeding on a Sunday"
# custom:
#   example:
#     id: "all-well"
#     title: "Weeding on a Sunday"
#     facts: {smoking: false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"smoking": false}}
	answer.allow == true
}

# Example: Vaping by the gazebo
# It is smoking or vaping.
# The answer should be no.

# METADATA
# title: "Vaping by the gazebo"
# custom:
#   example:
#     id: "not-smoking"
#     title: "Vaping by the gazebo"
#     facts: {smoking: true}
#     expect: {allow: false, because: ["smoking"]}
test_not_smoking if {
	answer := policy.decision with input as {"facts": {"smoking": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"smoking"}
}
