# The examples of Approving a purchase, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["approving-a-purchase_test"]

import data.handbook.carver.policies["approving-a-purchase"] as policy
import rego.v1

# Example: The water bill
# It is a routine, recurring operating expense, it is not, and its cost is $80.
# The answer should be the Treasurer.

# METADATA
# title: "The water bill"
# custom:
#   example:
#     id: "water"
#     title: "The water bill"
#     facts: {routine: true, emergency: false, "expense-cost": 80}
#     expect: {outcome: "treasurer"}
test_water if {
	answer := policy.decision with input as {"facts": {"routine": true, "emergency": false, "expense-cost": 80}}
	answer.outcome == "treasurer"
}

# Example: A burst pipe
# It is not, it is an emergency, to protect people, property or plants,
# and its cost is $200.
# The answer should be Garden Leadership, reported at the next meeting.

# METADATA
# title: "A burst pipe"
# custom:
#   example:
#     id: "pipe"
#     title: "A burst pipe"
#     facts: {routine: false, emergency: true, "expense-cost": 200}
#     expect: {outcome: "leadership"}
test_pipe if {
	answer := policy.decision with input as {"facts": {"routine": false, "emergency": true, "expense-cost": 200}}
	answer.outcome == "leadership"
}

# Example: A new bench for $150
# It is not, it is not, and its cost is $150.
# The answer should be a majority vote of the membership, in advance.

# METADATA
# title: "A new bench for $150"
# custom:
#   example:
#     id: "bench"
#     title: "A new bench for $150"
#     facts: {routine: false, emergency: false, "expense-cost": 150}
#     expect: {outcome: "members"}
test_bench if {
	answer := policy.decision with input as {"facts": {"routine": false, "emergency": false, "expense-cost": 150}}
	answer.outcome == "members"
}

# Example: Seedlings for $60
# It is not, it is not, and its cost is $60.
# The answer should be Garden Leadership.

# METADATA
# title: "Seedlings for $60"
# custom:
#   example:
#     id: "sixty"
#     title: "Seedlings for $60"
#     facts: {routine: false, emergency: false, "expense-cost": 60}
#     expect: {outcome: "officers"}
test_sixty if {
	answer := policy.decision with input as {"facts": {"routine": false, "emergency": false, "expense-cost": 60}}
	answer.outcome == "officers"
}

# Example: Twine for $12
# It is not, it is not, and its cost is $12.
# The answer should be Garden Leadership.

# METADATA
# title: "Twine for $12"
# custom:
#   example:
#     id: "twine"
#     title: "Twine for $12"
#     facts: {routine: false, emergency: false, "expense-cost": 12}
#     expect: {outcome: "officers"}
test_twine if {
	answer := policy.decision with input as {"facts": {"routine": false, "emergency": false, "expense-cost": 12}}
	answer.outcome == "officers"
}
