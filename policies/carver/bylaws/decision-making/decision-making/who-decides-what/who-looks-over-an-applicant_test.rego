# The examples of Who looks over somebody who asks to join, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["who-looks-over-an-applicant_test"]

import data.handbook.carver.policies["who-looks-over-an-applicant"] as policy
import rego.v1

# Example: Anybody who asks to join
# The answer should be Garden Leadership.

# METADATA
# title: "Anybody who asks to join"
# custom:
#   example:
#     id: "anybody"
#     title: "Anybody who asks to join"
#     facts: {}
#     expect: {outcome: "whoever"}
test_anybody if {
	answer := policy.decision with input as {"facts": {}}
	answer.outcome == "whoever"
}
