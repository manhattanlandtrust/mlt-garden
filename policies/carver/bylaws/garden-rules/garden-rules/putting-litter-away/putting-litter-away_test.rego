# The examples of Putting litter away, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.carver.tests["putting-litter-away_test"]

import data.handbook.carver.policies["putting-litter-away"] as policy
import rego.v1

# Example: Wrappers in a tied bag, leaves in the compost
# The litter is in a trash bag, closed and the sticks,
# weeds and leaves are in the compost.
# The answer should be yes.

# METADATA
# title: "Wrappers in a tied bag, leaves in the compost"
# custom:
#   example:
#     id: "all-well"
#     title: "Wrappers in a tied bag, leaves in the compost"
#     facts: {"bagged-and-closed": true, "plants-composted": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"bagged-and-closed": true, "plants-composted": true}}
	answer.allow == true
}

# Example: An open bag by the gate
# The litter is loose, or its bag is open and the sticks,
# weeds and leaves are in the compost.
# The answer should be no, because of (a).

# METADATA
# title: "An open bag by the gate"
# custom:
#   example:
#     id: "not-bagged-and-closed"
#     title: "An open bag by the gate"
#     facts: {"bagged-and-closed": false, "plants-composted": true}
#     expect: {allow: false, because: ["bagged-and-closed"]}
test_not_bagged_and_closed if {
	answer := policy.decision with input as {"facts": {"bagged-and-closed": false, "plants-composted": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"bagged-and-closed"}
}

# Example: Leaves in the trash bag
# The litter is in a trash bag, closed and there are sticks,
# weeds or leaves in the trash.
# The answer should be no, because of (b).

# METADATA
# title: "Leaves in the trash bag"
# custom:
#   example:
#     id: "not-plants-composted"
#     title: "Leaves in the trash bag"
#     facts: {"bagged-and-closed": true, "plants-composted": false}
#     expect: {allow: false, because: ["plants-composted"]}
test_not_plants_composted if {
	answer := policy.decision with input as {"facts": {"bagged-and-closed": true, "plants-composted": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"plants-composted"}
}
