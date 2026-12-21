# The examples of Removing garden property, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["removing-garden-property_test"]

import data.handbook.carver.policies["removing-garden-property"] as policy
import data.org.fairgarden.operations.policies["abandoned-items"] as standard
import rego.v1

# Example: A broken bench, voted out, owner warned
# The members voted to remove it and the times its owner was warned is 1.
# The answer should be yes.

# METADATA
# title: "A broken bench, voted out, owner warned"
# custom:
#   example:
#     id: "old-bench"
#     title: "A broken bench, voted out, owner warned"
#     facts: {"members-voted": true, warnings: 1}
#     expect: {allow: true}
test_old_bench if {
	answer := policy.decision with input as {"facts": {"members-voted": true, "warnings": 1}}
	answer.allow == true
}

# Example: Voted out, owner never told
# The members voted to remove it and the times its owner was warned is 0.
# The answer should be no.

# METADATA
# title: "Voted out, owner never told"
# custom:
#   example:
#     id: "unwarned"
#     title: "Voted out, owner never told"
#     facts: {"members-voted": true, warnings: 0}
#     expect: {allow: false, because: ["voted"]}
test_unwarned if {
	answer := policy.decision with input as {"facts": {"members-voted": true, "warnings": 0}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"voted"}
}

# What it allows in "A broken bench, voted out, owner warned",
# nothing these documents follow refuses outright in the standard it answers.
test_old_bench_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"members-voted": true,
			"warnings": 1,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["removing-garden-property"].decision`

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
