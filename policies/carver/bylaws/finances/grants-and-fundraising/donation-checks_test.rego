# The examples of Donation checks, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["donation-checks_test"]

import data.handbook.carver.policies["donation-checks"] as policy
import data.org.fairgarden.donations.policies.checks as standard
import rego.v1

# Example: A check to MLT, for Carver
# It is payable to The Manhattan Land Trust and it is noted as being for Carver
# Community Garden.
# The answer should be yes.

# METADATA
# title: "A check to MLT, for Carver"
# custom:
#   example:
#     id: "check"
#     title: "A check to MLT, for Carver"
#     facts: {"payable-to-sponsor": true, "notes-the-member": true}
#     expect: {allow: true}
test_check if {
	answer := policy.decision with input as {"facts": {"payable-to-sponsor": true, "notes-the-member": true}}
	answer.allow == true
}

# Example: A check made out to a member
# It is payable to someone else and it is noted as being for Carver
# Community Garden.
# The answer should be no.

# METADATA
# title: "A check made out to a member"
# custom:
#   example:
#     id: "to-a-member"
#     title: "A check made out to a member"
#     facts: {"payable-to-sponsor": false, "notes-the-member": true}
#     expect: {allow: false, because: ["payable"]}
test_to_a_member if {
	answer := policy.decision with input as {"facts": {"payable-to-sponsor": false, "notes-the-member": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"payable"}
}

# What it allows in "A check to MLT, for Carver",
# nothing these documents follow refuses outright in the standard it answers.
test_check_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"payable-to-sponsor": true,
			"notes-the-member": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["donation-checks"].decision`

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
