# The examples of No alcohol or drugs, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.carver.tests["no-alcohol-or-drugs_test"]

import data.handbook.carver.policies["no-alcohol-or-drugs"] as policy
import rego.v1

# Example: A birthday with lemonade
# It involves no alcohol and it involves no drugs and no illegal plant.
# The answer should be yes.

# METADATA
# title: "A birthday with lemonade"
# custom:
#   example:
#     id: "all-well"
#     title: "A birthday with lemonade"
#     facts: {alcohol: false, "illicit-drugs": false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"alcohol": false, "illicit-drugs": false}}
	answer.allow == true
}

# Example: A beer at the picnic table
# It involves alcohol and it involves no drugs and no illegal plant.
# The answer should be no, because of (a).

# METADATA
# title: "A beer at the picnic table"
# custom:
#   example:
#     id: "not-alcohol"
#     title: "A beer at the picnic table"
#     facts: {alcohol: true, "illicit-drugs": false}
#     expect: {allow: false, because: ["alcohol"]}
test_not_alcohol if {
	answer := policy.decision with input as {"facts": {"alcohol": true, "illicit-drugs": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"alcohol"}
}

# Example: An illegal plant among the tomatoes
# It involves no alcohol and it involves drugs, or growing an illegal substance.
# The answer should be no, because of (b).

# METADATA
# title: "An illegal plant among the tomatoes"
# custom:
#   example:
#     id: "not-illicit-drugs"
#     title: "An illegal plant among the tomatoes"
#     facts: {alcohol: false, "illicit-drugs": true}
#     expect: {allow: false, because: ["illicit-drugs"]}
test_not_illicit_drugs if {
	answer := policy.decision with input as {"facts": {"alcohol": false, "illicit-drugs": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"illicit-drugs"}
}
