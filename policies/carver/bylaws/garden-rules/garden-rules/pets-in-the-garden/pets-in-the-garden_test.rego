# The examples of Pets in the garden, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["pets-in-the-garden_test"]

import data.handbook.carver.policies["pets-in-the-garden"] as policy
import data.org.fairgarden.operations.policies.animals as standard
import rego.v1

# Example: A guide dog
# It is a service animal, not a pet.
# The answer should be yes.

# METADATA
# title: "A guide dog"
# custom:
#   example:
#     id: "guide"
#     title: "A guide dog"
#     facts: {"is-a-pet": false}
#     expect: {allow: true}
test_guide if {
	answer := policy.decision with input as {"facts": {"is-a-pet": false}}
	answer.allow == true
}

# Example: A dog inside the gate
# It is a pet.
# The answer should be no.

# METADATA
# title: "A dog inside the gate"
# custom:
#   example:
#     id: "dog"
#     title: "A dog inside the gate"
#     facts: {"is-a-pet": true}
#     expect: {allow: false, because: ["no-pets"]}
test_dog if {
	answer := policy.decision with input as {"facts": {"is-a-pet": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-pets"}
}

# What it allows in "A guide dog", nothing these documents follow refuses
# outright in the standard it answers.
test_guide_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"is-a-pet": false}, "tenant": "carver"}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["pets-in-the-garden"].decision`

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
