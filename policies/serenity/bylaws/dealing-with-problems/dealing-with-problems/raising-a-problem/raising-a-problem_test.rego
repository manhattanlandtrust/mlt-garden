# The examples of Raising a problem, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.serenity.tests["raising-a-problem_test"]

import data.handbook.serenity.policies["raising-a-problem"] as policy
import rego.v1

# Example: Brought up on Tuesday, and the member told by the President
# It was brought up at a garden meeting and the President
# or next presiding officer told the member of it.
# The answer should be yes.

# METADATA
# title: "Brought up on Tuesday, and the member told by the President"
# custom:
#   example:
#     id: "all-well"
#     title: "Brought up on Tuesday, and the member told by the President"
#     facts: {"brought-up-at-a-meeting": true, "member-told": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"brought-up-at-a-meeting": true, "member-told": true}}
	answer.allow == true
}

# Example: Settled among a few, between meetings
# It was never brought up at a garden meeting and the President
# or next presiding officer told the member of it.
# The answer should be no, because of (a).

# METADATA
# title: "Settled among a few, between meetings"
# custom:
#   example:
#     id: "not-brought-up-at-a-meeting"
#     title: "Settled among a few, between meetings"
#     facts: {"brought-up-at-a-meeting": false, "member-told": true}
#     expect: {allow: false, because: ["brought-up-at-a-meeting"]}
test_not_brought_up_at_a_meeting if {
	answer := policy.decision with input as {"facts": {"brought-up-at-a-meeting": false, "member-told": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"brought-up-at-a-meeting"}
}

# Example: The member hears of it from a neighbor
# It was brought up at a garden meeting and the member was not told of it.
# The answer should be no, because of (b).

# METADATA
# title: "The member hears of it from a neighbor"
# custom:
#   example:
#     id: "not-member-told"
#     title: "The member hears of it from a neighbor"
#     facts: {"brought-up-at-a-meeting": true, "member-told": false}
#     expect: {allow: false, because: ["member-told"]}
test_not_member_told if {
	answer := policy.decision with input as {"facts": {"brought-up-at-a-meeting": true, "member-told": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"member-told"}
}
