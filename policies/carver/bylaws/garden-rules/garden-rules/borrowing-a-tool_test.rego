# The examples of Borrowing a tool, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["borrowing-a-tool_test"]

import data.handbook.carver.policies["borrowing-a-tool"] as policy
import data.org.fairgarden.operations.policies["resource-lending"] as standard
import rego.v1

# Example: A wheelbarrow, with permission
# They had permission first.
# The answer should be yes.

# METADATA
# title: "A wheelbarrow, with permission"
# custom:
#   example:
#     id: "asked"
#     title: "A wheelbarrow, with permission"
#     facts: {cleared: true}
#     expect: {allow: true}
test_asked if {
	answer := policy.decision with input as {"facts": {"cleared": true}}
	answer.allow == true
}

# Example: A spade taken home unasked
# They did not ask.
# The answer should be no.

# METADATA
# title: "A spade taken home unasked"
# custom:
#   example:
#     id: "home"
#     title: "A spade taken home unasked"
#     facts: {cleared: false}
#     expect: {allow: false, because: ["permission"]}
test_home if {
	answer := policy.decision with input as {"facts": {"cleared": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"permission"}
}

# What it allows in "A wheelbarrow, with permission",
# nothing these documents follow refuses outright in the standard it answers.
test_asked_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"cleared": true}, "tenant": "carver"}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["borrowing-a-tool"].decision`

# Whether an answer beneath this one, of an organization these documents follow,
# refuses outright: for what it was told, and not for what it was not.
refused_beneath(answer) if {
	some mine in answer.by
	mine.by == own
	some other in answer.by
	other.layer < mine.layer
	other.decision.allow == false
	not lacking(other)
}

# Whether an answer wants facts it was not told.
lacking(other) if count(other.decision.missing) > 0
