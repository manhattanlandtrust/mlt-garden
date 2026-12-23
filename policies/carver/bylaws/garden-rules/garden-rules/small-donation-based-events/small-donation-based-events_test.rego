# The examples of Small donation-based events, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["small-donation-based-events_test"]

import data.handbook.carver.policies["small-donation-based-events"] as policy
import data.org.fairgarden.events.policies["small-events"] as standard
import rego.v1

# Example: A pay-what-you-can workshop
# Every garden rule is followed and the garden stays open to the community.
# The answer should be yes.

# METADATA
# title: "A pay-what-you-can workshop"
# custom:
#   example:
#     id: "workshop"
#     title: "A pay-what-you-can workshop"
#     facts: {"rules-followed": true, "space-stays-open": true}
#     expect: {allow: true}
test_workshop if {
	answer := policy.decision with input as {"facts": {"rules-followed": true, "space-stays-open": true}}
	answer.allow == true
}

# Example: The gate closed for it
# Every garden rule is followed and it is closed for it.
# The answer should be no.

# METADATA
# title: "The gate closed for it"
# custom:
#   example:
#     id: "closed"
#     title: "The gate closed for it"
#     facts: {"rules-followed": true, "space-stays-open": false}
#     expect: {allow: false, because: ["rules"]}
test_closed if {
	answer := policy.decision with input as {"facts": {"rules-followed": true, "space-stays-open": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"rules"}
}

# What it allows in "A pay-what-you-can workshop",
# nothing these documents follow refuses outright in the standard it answers.
test_workshop_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"rules-followed": true,
			"space-stays-open": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["small-donation-based-events"].decision`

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
