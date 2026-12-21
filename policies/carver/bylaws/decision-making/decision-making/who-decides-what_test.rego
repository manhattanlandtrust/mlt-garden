# The examples of Who decides what, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["who-decides-what_test"]

import data.handbook.carver.policies["who-decides-what"] as policy
import rego.v1

# Example: Who gets the free plot
# What is being decided is assigning garden plots.
# The answer should be Garden Leadership.

# METADATA
# title: "Who gets the free plot"
# custom:
#   example:
#     id: "plots"
#     title: "Who gets the free plot"
#     facts: {"decision-kind": "plots"}
#     expect: {outcome: "leadership"}
test_plots if {
	answer := policy.decision with input as {"facts": {"decision-kind": "plots"}}
	answer.outcome == "leadership"
}

# Example: A change to the bylaws
# What is being decided is amending the bylaws.
# The answer should be the General Membership.

# METADATA
# title: "A change to the bylaws"
# custom:
#   example:
#     id: "bylaws"
#     title: "A change to the bylaws"
#     facts: {"decision-kind": "bylaws"}
#     expect: {outcome: "membership"}
test_bylaws if {
	answer := policy.decision with input as {"facts": {"decision-kind": "bylaws"}}
	answer.outcome == "membership"
}

# Example: A new rule about compost
# What is being decided is anything else.
# The answer should be Garden Leadership, which decides whether it is
# significant enough for a membership vote.

# METADATA
# title: "A new rule about compost"
# custom:
#   example:
#     id: "other"
#     title: "A new rule about compost"
#     facts: {"decision-kind": "other"}
#     expect: {outcome: "significant"}
test_other if {
	answer := policy.decision with input as {"facts": {"decision-kind": "other"}}
	answer.outcome == "significant"
}
