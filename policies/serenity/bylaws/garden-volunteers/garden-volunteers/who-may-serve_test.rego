# The examples of Who may serve as an officer, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["who-may-serve_test"]

import data.handbook.serenity.policies["who-may-serve"] as policy
import data.org.fairgarden.membership.policies["holding-office"] as standard
import rego.v1

# Example: A member standing for secretary
# The kind of member they are is a garden member.
# The answer should be yes.

# METADATA
# title: "A member standing for secretary"
# custom:
#   example:
#     id: "member"
#     title: "A member standing for secretary"
#     facts: {kind: "member"}
#     expect: {allow: true}
test_member if {
	answer := policy.decision with input as {"facts": {"kind": "member"}}
	answer.allow == true
}

# Example: A volunteer
# The kind of member they are is a volunteer.
# The answer should be no.

# METADATA
# title: "A volunteer"
# custom:
#   example:
#     id: "volunteer"
#     title: "A volunteer"
#     facts: {kind: "volunteer"}
#     expect: {allow: false, because: ["member"]}
test_volunteer if {
	answer := policy.decision with input as {"facts": {"kind": "volunteer"}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"member"}
}

# What it allows in "A member standing for secretary",
# nothing these documents follow refuses outright in the standard it answers.
test_member_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"kind": "member"}, "tenant": "serenity"}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["who-may-serve"].decision`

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
