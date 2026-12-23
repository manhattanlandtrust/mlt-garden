# The examples of No illicit drugs, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.serenity.tests["no-illicit-drugs_test"]

import data.handbook.serenity.policies["no-illicit-drugs"] as policy
import rego.v1

# Example: Weeding on a Saturday
# It involves no illicit drugs.
# The answer should be yes.

# METADATA
# title: "Weeding on a Saturday"
# custom:
#   example:
#     id: "all-well"
#     title: "Weeding on a Saturday"
#     facts: {"illicit-drugs": false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"illicit-drugs": false}}
	answer.allow == true
}

# Example: Illicit drugs behind the shed
# It involves illicit drug use.
# The answer should be no.

# METADATA
# title: "Illicit drugs behind the shed"
# custom:
#   example:
#     id: "not-illicit-drugs"
#     title: "Illicit drugs behind the shed"
#     facts: {"illicit-drugs": true}
#     expect: {allow: false, because: ["illicit-drugs"]}
test_not_illicit_drugs if {
	answer := policy.decision with input as {"facts": {"illicit-drugs": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"illicit-drugs"}
}
