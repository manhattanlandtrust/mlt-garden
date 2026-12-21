# The examples of Keeping a key, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook.serenity.tests["keeping-a-key_test"]

import data.handbook.serenity.policies["keeping-a-key"] as policy
import data.org.fairgarden.operations.policies["key-care"] as standard
import rego.v1

# Example: A key kept safe
# They kept it to themselves, they never lost it, and they have not paid for it.
# The answer should be yes.

# METADATA
# title: "A key kept safe"
# custom:
#   example:
#     id: "kept"
#     title: "A key kept safe"
#     facts:
#       "copied-or-handed-on": false
#       "lost-one": false
#       "paid-for-lost": false
#     expect: {allow: true}
test_kept if {
	answer := policy.decision with input as {"facts": {
		"copied-or-handed-on": false,
		"lost-one": false,
		"paid-for-lost": false,
	}}
	answer.allow == true
}

# Example: A copy for a friend
# They copied it or gave it out, they never lost it,
# and they have not paid for it.
# The answer should be no, because of (a).

# METADATA
# title: "A copy for a friend"
# custom:
#   example:
#     id: "copied"
#     title: "A copy for a friend"
#     facts:
#       "copied-or-handed-on": true
#       "lost-one": false
#       "paid-for-lost": false
#     expect: {allow: false, because: ["not-copied"]}
test_copied if {
	answer := policy.decision with input as {"facts": {
		"copied-or-handed-on": true,
		"lost-one": false,
		"paid-for-lost": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"not-copied"}
}

# Example: Lost it, and paid for another
# They kept it to themselves, they lost their key,
# and they paid for the second copy.
# The answer should be yes.

# METADATA
# title: "Lost it, and paid for another"
# custom:
#   example:
#     id: "paid"
#     title: "Lost it, and paid for another"
#     facts:
#       "copied-or-handed-on": false
#       "lost-one": true
#       "paid-for-lost": true
#     expect: {allow: true}
test_paid if {
	answer := policy.decision with input as {"facts": {
		"copied-or-handed-on": false,
		"lost-one": true,
		"paid-for-lost": true,
	}}
	answer.allow == true
}

# Example: Lost it, and never paid
# They kept it to themselves, they lost their key,
# and they have not paid for it.
# The answer should be no, because of (b).

# METADATA
# title: "Lost it, and never paid"
# custom:
#   example:
#     id: "unpaid"
#     title: "Lost it, and never paid"
#     facts:
#       "copied-or-handed-on": false
#       "lost-one": true
#       "paid-for-lost": false
#     expect: {allow: false, because: ["paid"]}
test_unpaid if {
	answer := policy.decision with input as {"facts": {
		"copied-or-handed-on": false,
		"lost-one": true,
		"paid-for-lost": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"paid"}
}

# What it allows in "A key kept safe", nothing these documents follow refuses
# outright in the standard it answers.
test_kept_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"copied-or-handed-on": false,
			"lost-one": false,
			"paid-for-lost": false,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Lost it, and paid for another",
# nothing these documents follow refuses outright in the standard it answers.
test_paid_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"copied-or-handed-on": false,
			"lost-one": true,
			"paid-for-lost": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["keeping-a-key"].decision`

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
