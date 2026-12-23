# The examples of What a newcomer is at first, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["what-a-newcomer-is_test"]

import data.handbook.serenity.policies["what-a-newcomer-is"] as policy
import rego.v1

# Example: Anybody who asks to join
# The answer should be a participant, on probation.

# METADATA
# title: "Anybody who asks to join"
# custom:
#   example:
#     id: "anybody"
#     title: "Anybody who asks to join"
#     facts: {}
#     expect: {outcome: "probationary"}
test_anybody if {
	answer := policy.decision with input as {"facts": {}}
	answer.outcome == "probationary"
}
