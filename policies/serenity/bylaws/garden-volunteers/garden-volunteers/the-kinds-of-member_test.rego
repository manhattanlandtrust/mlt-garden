# The examples of Members and volunteers, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["the-kinds-of-member_test"]

import data.handbook.serenity.policies["the-kinds-of-member"] as policy
import rego.v1

# Example: Voted in last season
# The members voted to accept them as a member and they were never accepted as
# a volunteer.
# The answer should be a garden member.

# METADATA
# title: "Voted in last season"
# custom:
#   example:
#     id: "member"
#     title: "Voted in last season"
#     facts: {"voted-full": true, "voted-friend": false}
#     expect: {outcome: "member"}
test_member if {
	answer := policy.decision with input as {"facts": {"voted-full": true, "voted-friend": false}}
	answer.outcome == "member"
}

# Example: Helps on Saturdays, accepted as a volunteer
# They were never voted in as a member and they were accepted as a volunteer.
# The answer should be a volunteer.

# METADATA
# title: "Helps on Saturdays, accepted as a volunteer"
# custom:
#   example:
#     id: "volunteer"
#     title: "Helps on Saturdays, accepted as a volunteer"
#     facts: {"voted-full": false, "voted-friend": true}
#     expect: {outcome: "volunteer"}
test_volunteer if {
	answer := policy.decision with input as {"facts": {"voted-full": false, "voted-friend": true}}
	answer.outcome == "volunteer"
}

# Example: Someone passing by
# They were never voted in as a member and they were never accepted as
# a volunteer.
# The answer should be a visitor.

# METADATA
# title: "Someone passing by"
# custom:
#   example:
#     id: "visitor"
#     title: "Someone passing by"
#     facts: {"voted-full": false, "voted-friend": false}
#     expect: {outcome: "visitor"}
test_visitor if {
	answer := policy.decision with input as {"facts": {"voted-full": false, "voted-friend": false}}
	answer.outcome == "visitor"
}
