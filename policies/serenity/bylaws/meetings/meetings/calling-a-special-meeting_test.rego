# The examples of Calling a special meeting, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["calling-a-special-meeting_test"]

import data.handbook.serenity.policies["calling-a-special-meeting"] as policy
import data.org.fairgarden.meetings.policies["special-meetings"] as standard
import rego.v1

# Example: A broken fence, the officers agreeing
# An officer brought a member’s request to the executive committee
# and the officers agreed to call it.
# The answer should be yes.

# METADATA
# title: "A broken fence, the officers agreeing"
# custom:
#   example:
#     id: "the-fence"
#     title: "A broken fence, the officers agreeing"
#     facts: {"officer-calling": true, "officers-agree": true}
#     expect: {allow: true}
test_the_fence if {
	answer := policy.decision with input as {"facts": {"officer-calling": true, "officers-agree": true}}
	answer.allow == true
}

# Example: Nobody asked an officer
# No officer brought it and the officers agreed to call it.
# The answer should be no, because of (a).

# METADATA
# title: "Nobody asked an officer"
# custom:
#   example:
#     id: "unasked"
#     title: "Nobody asked an officer"
#     facts: {"officer-calling": false, "officers-agree": true}
#     expect: {allow: false, because: ["asked"]}
test_unasked if {
	answer := policy.decision with input as {"facts": {"officer-calling": false, "officers-agree": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"asked"}
}

# Example: The officers did not agree
# An officer brought a member’s request to the executive committee
# and the officers did not agree.
# The answer should be no, because of (b).

# METADATA
# title: "The officers did not agree"
# custom:
#   example:
#     id: "disagreed"
#     title: "The officers did not agree"
#     facts: {"officer-calling": true, "officers-agree": false}
#     expect: {allow: false, because: ["agreed"]}
test_disagreed if {
	answer := policy.decision with input as {"facts": {"officer-calling": true, "officers-agree": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"agreed"}
}

# What it allows in "A broken fence, the officers agreeing",
# nothing these documents follow refuses outright in the standard it answers.
test_the_fence_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"officer-calling": true,
			"officers-agree": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["calling-a-special-meeting"].decision`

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
