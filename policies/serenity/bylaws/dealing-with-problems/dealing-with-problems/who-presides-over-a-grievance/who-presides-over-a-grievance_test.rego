# The examples of Who presides over a grievance, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["who-presides-over-a-grievance_test"]

import data.handbook.serenity.policies["who-presides-over-a-grievance"] as policy
import rego.v1

# Example: A complaint about a member
# It is against someone else.
# The answer should be the President.

# METADATA
# title: "A complaint about a member"
# custom:
#   example:
#     id: "member"
#     title: "A complaint about a member"
#     facts: {"against-the-president": false}
#     expect: {outcome: "president"}
test_member if {
	answer := policy.decision with input as {"facts": {"against-the-president": false}}
	answer.outcome == "president"
}

# Example: A complaint about the President
# The allegation is against the President.
# The answer should be the next presiding officer.

# METADATA
# title: "A complaint about the President"
# custom:
#   example:
#     id: "president"
#     title: "A complaint about the President"
#     facts: {"against-the-president": true}
#     expect: {outcome: "next"}
test_president if {
	answer := policy.decision with input as {"facts": {"against-the-president": true}}
	answer.outcome == "next"
}
