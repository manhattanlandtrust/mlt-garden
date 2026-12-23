# The examples of Getting help with duties, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["getting-help-with-duties_test"]

import data.handbook.serenity.policies["getting-help-with-duties"] as policy
import rego.v1

# Example: The Secretary knows, and a neighbor waters for two weeks
# They told a member of the executive committee and another member is helping
# out temporarily.
# The answer should be yes.

# METADATA
# title: "The Secretary knows, and a neighbor waters for two weeks"
# custom:
#   example:
#     id: "all-well"
#     title: "The Secretary knows, and a neighbor waters for two weeks"
#     facts: {"executive-told": true, "help-found": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"executive-told": true, "help-found": true}}
	answer.allow == true
}

# Example: Away for a month, without a word
# They told nobody on the executive committee and another member is helping
# out temporarily.
# The answer should be no, because of (a).

# METADATA
# title: "Away for a month, without a word"
# custom:
#   example:
#     id: "not-executive-told"
#     title: "Away for a month, without a word"
#     facts: {"executive-told": false, "help-found": true}
#     expect: {allow: false, because: ["executive-told"]}
test_not_executive_told if {
	answer := policy.decision with input as {"facts": {"executive-told": false, "help-found": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"executive-told"}
}

# Example: Told, but nobody to take over
# They told a member of the executive committee and nobody is helping out.
# The answer should be no, because of (b).

# METADATA
# title: "Told, but nobody to take over"
# custom:
#   example:
#     id: "not-help-found"
#     title: "Told, but nobody to take over"
#     facts: {"executive-told": true, "help-found": false}
#     expect: {allow: false, because: ["help-found"]}
test_not_help_found if {
	answer := policy.decision with input as {"facts": {"executive-told": true, "help-found": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"help-found"}
}
