# The examples of What a newcomer is at first, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["what-a-newcomer-is_test"]

import data.handbook.carver.policies["what-a-newcomer-is"] as policy
import rego.v1

# Example: Anybody who asks to join
# The answer should be a Full Member.

# METADATA
# title: "Anybody who asks to join"
# custom:
#   example:
#     id: "anybody"
#     title: "Anybody who asks to join"
#     facts: {}
#     expect: {outcome: "active"}
test_anybody if {
	answer := policy.decision with input as {"facts": {}}
	answer.outcome == "active"
}
