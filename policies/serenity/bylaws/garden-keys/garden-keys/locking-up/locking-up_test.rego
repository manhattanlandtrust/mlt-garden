# The examples of Locking up, and opening to the public, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["locking-up_test"]

import data.handbook.serenity.policies["locking-up"] as policy
import data.org.fairgarden.operations.policies["locking-up"] as standard
import rego.v1

# Example: There while open, locked on leaving
# They locked the gate when they left and they are there whenever it is open to
# the public.
# The answer should be yes.

# METADATA
# title: "There while open, locked on leaving"
# custom:
#   example:
#     id: "locked"
#     title: "There while open, locked on leaving"
#     facts: {"gate-locked": true, "present-while-open": true}
#     expect: {allow: true}
test_locked if {
	answer := policy.decision with input as {"facts": {"gate-locked": true, "present-while-open": true}}
	answer.allow == true
}

# Example: The gate left open, nobody there
# They locked the gate when they left and they left it open with nobody there.
# The answer should be no.

# METADATA
# title: "The gate left open, nobody there"
# custom:
#   example:
#     id: "open"
#     title: "The gate left open, nobody there"
#     facts: {"gate-locked": true, "present-while-open": false}
#     expect: {allow: false, because: ["locked"]}
test_open if {
	answer := policy.decision with input as {"facts": {"gate-locked": true, "present-while-open": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"locked"}
}

# What it allows in "There while open, locked on leaving",
# nothing these documents follow refuses outright in the standard it answers.
test_locked_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"gate-locked": true,
			"present-while-open": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["locking-up"].decision`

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
