# The examples of Holding an event, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.serenity.tests["holding-an-event_test"]

import data.handbook.serenity.policies["holding-an-event"] as policy
import data.org.fairgarden.events.policies["event-approval"] as standard
import rego.v1

# Example: The harvest party, voted on
# It is a joint effort of the members and the membership agreed to it by a
# majority vote.
# The answer should be yes.

# METADATA
# title: "The harvest party, voted on"
# custom:
#   example:
#     id: "harvest"
#     title: "The harvest party, voted on"
#     facts: {"joint-effort": true, "event-endorsed": true}
#     expect: {allow: true}
test_harvest if {
	answer := policy.decision with input as {"facts": {"joint-effort": true, "event-endorsed": true}}
	answer.allow == true
}

# Example: One member’s birthday party
# It is one member’s own and the membership agreed to it by a majority vote.
# The answer should be no, because of (a).

# METADATA
# title: "One member’s birthday party"
# custom:
#   example:
#     id: "own-party"
#     title: "One member’s birthday party"
#     facts: {"joint-effort": false, "event-endorsed": true}
#     expect: {allow: false, because: ["joint"]}
test_own_party if {
	answer := policy.decision with input as {"facts": {"joint-effort": false, "event-endorsed": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"joint"}
}

# Example: Never put to a vote
# It is a joint effort of the members and the membership has not agreed.
# The answer should be no, because of (b).

# METADATA
# title: "Never put to a vote"
# custom:
#   example:
#     id: "unvoted"
#     title: "Never put to a vote"
#     facts: {"joint-effort": true, "event-endorsed": false}
#     expect: {allow: false, because: ["agreed"]}
test_unvoted if {
	answer := policy.decision with input as {"facts": {"joint-effort": true, "event-endorsed": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"agreed"}
}

# What it allows in "The harvest party, voted on",
# nothing these documents follow refuses outright in the standard it answers.
test_harvest_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"joint-effort": true,
			"event-endorsed": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["holding-an-event"].decision`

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
