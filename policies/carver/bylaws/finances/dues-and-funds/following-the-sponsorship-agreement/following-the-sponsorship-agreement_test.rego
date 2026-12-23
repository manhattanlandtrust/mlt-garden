# The examples of Following the sponsorship agreement, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["following-the-sponsorship-agreement_test"]

import data.handbook.carver.policies["following-the-sponsorship-agreement"] as policy
import rego.v1

# Example: A deposit made as the agreement says
# It follows the Fiscal Sponsorship Agreement with MLT.
# The answer should be yes.

# METADATA
# title: "A deposit made as the agreement says"
# custom:
#   example:
#     id: "all-well"
#     title: "A deposit made as the agreement says"
#     facts: {"follows-the-agreement": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"follows-the-agreement": true}}
	answer.allow == true
}

# Example: Dues kept in a member’s own account, against the agreement
# It goes against the agreement.
# The answer should be no.

# METADATA
# title: "Dues kept in a member’s own account, against the agreement"
# custom:
#   example:
#     id: "not-follows-the-agreement"
#     title: "Dues kept in a member’s own account, against the agreement"
#     facts: {"follows-the-agreement": false}
#     expect: {allow: false, because: ["follows-the-agreement"]}
test_not_follows_the_agreement if {
	answer := policy.decision with input as {"facts": {"follows-the-agreement": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"follows-the-agreement"}
}
