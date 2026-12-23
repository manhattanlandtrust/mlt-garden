# The examples of Dues in hardship, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["dues-in-hardship_test"]

import data.handbook.carver.policies["dues-in-hardship"] as policy
import rego.v1

# Example: A member who can pay
# They can afford them.
# The answer should be the dues.

# METADATA
# title: "A member who can pay"
# custom:
#   example:
#     id: "able"
#     title: "A member who can pay"
#     facts: {"unable-to-afford": false}
#     expect: {outcome: "dues"}
test_able if {
	answer := policy.decision with input as {"facts": {"unable-to-afford": false}}
	answer.outcome == "dues"
}

# Example: A member out of work
# They cannot afford the dues.
# The answer should be as discussed case by case:
# more volunteer hours instead, dues sponsored by other members, or donations.

# METADATA
# title: "A member out of work"
# custom:
#   example:
#     id: "hardship"
#     title: "A member out of work"
#     facts: {"unable-to-afford": true}
#     expect: {outcome: "arranged"}
test_hardship if {
	answer := policy.decision with input as {"facts": {"unable-to-afford": true}}
	answer.outcome == "arranged"
}
