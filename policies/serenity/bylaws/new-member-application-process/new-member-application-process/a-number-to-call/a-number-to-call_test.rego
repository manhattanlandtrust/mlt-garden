# The examples of A number to call, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.serenity.tests["a-number-to-call_test"]

import data.handbook.serenity.policies["a-number-to-call"] as policy
import rego.v1

# Example: The hours, and a number under them
# It has a contact number for the garden.
# The answer should be yes.

# METADATA
# title: "The hours, and a number under them"
# custom:
#   example:
#     id: "all-well"
#     title: "The hours, and a number under them"
#     facts: {"contact-number-posted": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"contact-number-posted": true}}
	answer.allow == true
}

# Example: Only the hours on it
# It has no contact number.
# The answer should be no.

# METADATA
# title: "Only the hours on it"
# custom:
#   example:
#     id: "not-contact-number-posted"
#     title: "Only the hours on it"
#     facts: {"contact-number-posted": false}
#     expect: {allow: false, because: ["contact-number-posted"]}
test_not_contact_number_posted if {
	answer := policy.decision with input as {"facts": {"contact-number-posted": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"contact-number-posted"}
}
