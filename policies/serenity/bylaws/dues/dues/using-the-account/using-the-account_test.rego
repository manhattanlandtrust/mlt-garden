# The examples of Using the garden’s account, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["using-the-account_test"]

import data.handbook.serenity.policies["using-the-account"] as policy
import data.org.fairgarden.finances.policies["account-signatures"] as standard
import rego.v1

# Example: A withdrawal two officers signed
# The number of officers who signed is 2 and it withdraws from the account.
# The answer should be yes.

# METADATA
# title: "A withdrawal two officers signed"
# custom:
#   example:
#     id: "withdrawal"
#     title: "A withdrawal two officers signed"
#     facts: {"authorized-signatures": 2, "opening-an-account": false}
#     expect: {allow: true}
test_withdrawal if {
	answer := policy.decision with input as {"facts": {"authorized-signatures": 2, "opening-an-account": false}}
	answer.allow == true
}

# Example: The treasurer alone
# The number of officers who signed is 1 and it withdraws from the account.
# The answer should be no, because of (a).

# METADATA
# title: "The treasurer alone"
# custom:
#   example:
#     id: "one"
#     title: "The treasurer alone"
#     facts: {"authorized-signatures": 1, "opening-an-account": false}
#     expect: {allow: false, because: ["two"]}
test_one if {
	answer := policy.decision with input as {"facts": {"authorized-signatures": 1, "opening-an-account": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"two"}
}

# Example: A new account, three officers signing
# The number of officers who signed is 3 and it opens a new account.
# The answer should be yes.

# METADATA
# title: "A new account, three officers signing"
# custom:
#   example:
#     id: "opening"
#     title: "A new account, three officers signing"
#     facts: {"authorized-signatures": 3, "opening-an-account": true}
#     expect: {allow: true}
test_opening if {
	answer := policy.decision with input as {"facts": {"authorized-signatures": 3, "opening-an-account": true}}
	answer.allow == true
}

# Example: A new account, two officers signing
# The number of officers who signed is 2 and it opens a new account.
# The answer should be no, because of (b).

# METADATA
# title: "A new account, two officers signing"
# custom:
#   example:
#     id: "opening-two"
#     title: "A new account, two officers signing"
#     facts: {"authorized-signatures": 2, "opening-an-account": true}
#     expect: {allow: false, because: ["three"]}
test_opening_two if {
	answer := policy.decision with input as {"facts": {"authorized-signatures": 2, "opening-an-account": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"three"}
}

# What it allows in "A withdrawal two officers signed",
# nothing these documents follow refuses outright in the standard it answers.
test_withdrawal_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"authorized-signatures": 2,
			"opening-an-account": false,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A new account, three officers signing",
# nothing these documents follow refuses outright in the standard it answers.
test_opening_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"authorized-signatures": 3,
			"opening-an-account": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["using-the-account"].decision`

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
