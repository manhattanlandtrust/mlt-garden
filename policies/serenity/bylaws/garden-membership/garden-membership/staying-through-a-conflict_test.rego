# The examples of Staying through a conflict, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["staying-through-a-conflict_test"]

import data.handbook.serenity.policies["staying-through-a-conflict"] as policy
import data.org.fairgarden.meetings.policies["conflicts-at-a-meeting"] as standard
import rego.v1

# Example: Settled, then leaving
# The conflict is resolved and it is not on the next agenda.
# The answer should be yes.

# METADATA
# title: "Settled, then leaving"
# custom:
#   example:
#     id: "settled"
#     title: "Settled, then leaving"
#     facts: {"conflict-resolved": true, "on-the-next-agenda": false}
#     expect: {allow: true}
test_settled if {
	answer := policy.decision with input as {"facts": {"conflict-resolved": true, "on-the-next-agenda": false}}
	answer.allow == true
}

# Example: Not settled, but on the next agenda
# The conflict is not resolved and it is on the next agenda.
# The answer should be yes.

# METADATA
# title: "Not settled, but on the next agenda"
# custom:
#   example:
#     id: "next-time"
#     title: "Not settled, but on the next agenda"
#     facts: {"conflict-resolved": false, "on-the-next-agenda": true}
#     expect: {allow: true}
test_next_time if {
	answer := policy.decision with input as {"facts": {"conflict-resolved": false, "on-the-next-agenda": true}}
	answer.allow == true
}

# Example: Walking out mid-argument
# The conflict is not resolved and it is not on the next agenda.
# The answer should be no.

# METADATA
# title: "Walking out mid-argument"
# custom:
#   example:
#     id: "walking-out"
#     title: "Walking out mid-argument"
#     facts: {"conflict-resolved": false, "on-the-next-agenda": false}
#     expect: {allow: false, because: ["settled"]}
test_walking_out if {
	answer := policy.decision with input as {"facts": {"conflict-resolved": false, "on-the-next-agenda": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"settled"}
}

# What it allows in "Settled, then leaving", nothing these documents follow
# refuses outright in the standard it answers.
test_settled_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"conflict-resolved": true,
			"on-the-next-agenda": false,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Not settled, but on the next agenda",
# nothing these documents follow refuses outright in the standard it answers.
test_next_time_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"conflict-resolved": false,
			"on-the-next-agenda": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["staying-through-a-conflict"].decision`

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
