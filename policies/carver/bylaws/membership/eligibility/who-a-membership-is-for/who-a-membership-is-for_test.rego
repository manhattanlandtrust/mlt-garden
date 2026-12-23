# The examples of Who a membership is for, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["who-a-membership-is-for_test"]

import data.handbook.carver.policies["who-a-membership-is-for"] as policy
import rego.v1

# Example: A family of four, as one household
# An adult holds it for themselves, or a household holds it.
# The answer should be yes.

# METADATA
# title: "A family of four, as one household"
# custom:
#   example:
#     id: "all-well"
#     title: "A family of four, as one household"
#     facts: {"adult-or-household": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"adult-or-household": true}}
	answer.allow == true
}

# Example: A child joining alone
# Neither an adult nor a household holds it.
# The answer should be no.

# METADATA
# title: "A child joining alone"
# custom:
#   example:
#     id: "not-adult-or-household"
#     title: "A child joining alone"
#     facts: {"adult-or-household": false}
#     expect: {allow: false, because: ["adult-or-household"]}
test_not_adult_or_household if {
	answer := policy.decision with input as {"facts": {"adult-or-household": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"adult-or-household"}
}
