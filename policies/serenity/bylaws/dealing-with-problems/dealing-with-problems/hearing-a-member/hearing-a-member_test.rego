# The examples of Hearing a member, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.serenity.tests["hearing-a-member_test"]

import data.handbook.serenity.policies["hearing-a-member"] as policy
import rego.v1

# Example: They explained, and were asked what would help
# They had a chance to explain, to the President or next presiding officer or,
# if they choose, to the members at a specially called meeting
# and they were asked if they need any assistance, and what would help.
# The answer should be yes.

# METADATA
# title: "They explained, and were asked what would help"
# custom:
#   example:
#     id: "all-well"
#     title: "They explained, and were asked what would help"
#     facts: {"had-a-chance-to-explain": true, "asked-about-help": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"had-a-chance-to-explain": true, "asked-about-help": true}}
	answer.allow == true
}

# Example: Judged without a word from them
# They had no chance to explain and they were asked if they need any assistance,
# and what would help.
# The answer should be no, because of (a).

# METADATA
# title: "Judged without a word from them"
# custom:
#   example:
#     id: "not-had-a-chance-to-explain"
#     title: "Judged without a word from them"
#     facts: {"had-a-chance-to-explain": false, "asked-about-help": true}
#     expect: {allow: false, because: ["had-a-chance-to-explain"]}
test_not_had_a_chance_to_explain if {
	answer := policy.decision with input as {"facts": {"had-a-chance-to-explain": false, "asked-about-help": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"had-a-chance-to-explain"}
}

# Example: Heard, and offered nothing
# They had a chance to explain, to the President or next presiding officer or,
# if they choose, to the members at a specially called meeting and nobody asked
# if they need help.
# The answer should be no, because of (b).

# METADATA
# title: "Heard, and offered nothing"
# custom:
#   example:
#     id: "not-asked-about-help"
#     title: "Heard, and offered nothing"
#     facts: {"had-a-chance-to-explain": true, "asked-about-help": false}
#     expect: {allow: false, because: ["asked-about-help"]}
test_not_asked_about_help if {
	answer := policy.decision with input as {"facts": {"had-a-chance-to-explain": true, "asked-about-help": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"asked-about-help"}
}
