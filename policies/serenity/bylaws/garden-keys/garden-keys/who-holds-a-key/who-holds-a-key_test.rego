# The examples of Who holds a key, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.serenity.tests["who-holds-a-key_test"]

import data.handbook.serenity.policies["who-holds-a-key"] as policy
import data.org.fairgarden.operations.policies["key-holding"] as standard
import rego.v1

# Example: A member
# The kind of member they are is a garden member and the garden group has
# not agreed.
# The answer should be yes.

# METADATA
# title: "A member"
# custom:
#   example:
#     id: "member"
#     title: "A member"
#     facts: {kind: "member", "group-agreed": false}
#     expect: {allow: true}
test_member if {
	answer := policy.decision with input as {"facts": {"kind": "member", "group-agreed": false}}
	answer.allow == true
}

# Example: A volunteer the group agreed to
# The kind of member they are is a volunteer and the garden group agreed they
# may have one.
# The answer should be yes.

# METADATA
# title: "A volunteer the group agreed to"
# custom:
#   example:
#     id: "volunteer-agreed"
#     title: "A volunteer the group agreed to"
#     facts: {kind: "volunteer", "group-agreed": true}
#     expect: {allow: true}
test_volunteer_agreed if {
	answer := policy.decision with input as {"facts": {"kind": "volunteer", "group-agreed": true}}
	answer.allow == true
}

# Example: A volunteer, nobody asked
# The kind of member they are is a volunteer and the garden group has
# not agreed.
# The answer should be no.

# METADATA
# title: "A volunteer, nobody asked"
# custom:
#   example:
#     id: "volunteer"
#     title: "A volunteer, nobody asked"
#     facts: {kind: "volunteer", "group-agreed": false}
#     expect: {allow: false, because: ["member"]}
test_volunteer if {
	answer := policy.decision with input as {"facts": {"kind": "volunteer", "group-agreed": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"member"}
}

# What it allows in "A member", nothing these documents follow refuses outright
# in the standard it answers.
test_member_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"kind": "member",
			"group-agreed": false,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A volunteer the group agreed to",
# nothing these documents follow refuses outright in the standard it answers.
test_volunteer_agreed_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"kind": "volunteer",
			"group-agreed": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["who-holds-a-key"].decision`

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
