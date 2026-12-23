# The examples of How serious a violation is, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["how-serious-it-is_test"]

import data.handbook.carver.policies["how-serious-it-is"] as policy
import rego.v1

# Example: A shed built without approval
# What they did is unauthorized structures or alterations.
# The answer should be one corrected from a verbal reminder up.

# METADATA
# title: "A shed built without approval"
# custom:
#   example:
#     id: "shed"
#     title: "A shed built without approval"
#     facts: {offense: "unauthorized-structures"}
#     expect: {outcome: "correctable"}
test_shed if {
	answer := policy.decision with input as {"facts": {"offense": "unauthorized-structures"}}
	answer.outcome == "correctable"
}

# Example: Taking a neighbor’s tools
# What they did is destroying or stealing garden property, plants, tools,
# furniture, plots, or amenities.
# The answer should be one that starts at a suspension of privileges.

# METADATA
# title: "Taking a neighbor’s tools"
# custom:
#   example:
#     id: "theft"
#     title: "Taking a neighbor’s tools"
#     facts: {offense: "destruction-or-theft"}
#     expect: {outcome: "grave"}
test_theft if {
	answer := policy.decision with input as {"facts": {"offense": "destruction-or-theft"}}
	answer.outcome == "grave"
}

# Example: Something the bylaws do not name
# What they did is something else.
# The answer should be neither: the bylaws do not list it.

# METADATA
# title: "Something the bylaws do not name"
# custom:
#   example:
#     id: "other"
#     title: "Something the bylaws do not name"
#     facts: {offense: "other"}
#     expect: {outcome: "unlisted"}
test_other if {
	answer := policy.decision with input as {"facts": {"offense": "other"}}
	answer.outcome == "unlisted"
}
