# The examples of Committing the garden, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["committing-the-garden_test"]

import data.handbook.carver.policies["committing-the-garden"] as policy
import rego.v1

# Example: Both committees authorized it
# The Executive Committee authorized it and the Special Projects Committee
# authorized it.
# The answer should be yes.

# METADATA
# title: "Both committees authorized it"
# custom:
#   example:
#     id: "all-well"
#     title: "Both committees authorized it"
#     facts: {"executive-authorized": true, "committee-authorized": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"executive-authorized": true, "committee-authorized": true}}
	answer.allow == true
}

# Example: Promising a brand a sign on the fence
# The Executive Committee did not authorize it and the Special Projects
# Committee authorized it.
# The answer should be no, because of (a).

# METADATA
# title: "Promising a brand a sign on the fence"
# custom:
#   example:
#     id: "not-executive-authorized"
#     title: "Promising a brand a sign on the fence"
#     facts: {"executive-authorized": false, "committee-authorized": true}
#     expect: {allow: false, because: ["executive-authorized"]}
test_not_executive_authorized if {
	answer := policy.decision with input as {"facts": {"executive-authorized": false, "committee-authorized": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"executive-authorized"}
}

# Example: With only the Executive Committee behind it
# The Executive Committee authorized it and the Special Projects Committee did
# not authorize it.
# The answer should be no, because of (b).

# METADATA
# title: "With only the Executive Committee behind it"
# custom:
#   example:
#     id: "not-committee-authorized"
#     title: "With only the Executive Committee behind it"
#     facts: {"executive-authorized": true, "committee-authorized": false}
#     expect: {allow: false, because: ["committee-authorized"]}
test_not_committee_authorized if {
	answer := policy.decision with input as {"facts": {"executive-authorized": true, "committee-authorized": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"committee-authorized"}
}
