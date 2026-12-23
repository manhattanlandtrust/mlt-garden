# The examples of The garden’s hours, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.serenity.tests["the-gardens-hours_test"]

import data.handbook.serenity.policies["the-gardens-hours"] as policy
import data.org.fairgarden.operations.policies["hours-of-use"] as standard
import rego.v1

# Example: A visitor at 6 pm
# They are not a garden member and the hour, on a 24-hour clock is 18.
# The answer should be yes.

# METADATA
# title: "A visitor at 6 pm"
# custom:
#   example:
#     id: "evening"
#     title: "A visitor at 6 pm"
#     facts: {"is-member": false, hour: 18}
#     expect: {allow: true}
test_evening if {
	answer := policy.decision with input as {"facts": {"is-member": false, "hour": 18}}
	answer.allow == true
}

# Example: A member watering at 10 pm
# They are a garden member and the hour, on a 24-hour clock is 22.
# The answer should be yes.

# METADATA
# title: "A member watering at 10 pm"
# custom:
#   example:
#     id: "member-late"
#     title: "A member watering at 10 pm"
#     facts: {"is-member": true, hour: 22}
#     expect: {allow: true}
test_member_late if {
	answer := policy.decision with input as {"facts": {"is-member": true, "hour": 22}}
	answer.allow == true
}

# Example: A visitor at 9:30 pm
# They are not a garden member and the hour, on a 24-hour clock is 21.5.
# The answer should be no.

# METADATA
# title: "A visitor at 9:30 pm"
# custom:
#   example:
#     id: "visitor-late"
#     title: "A visitor at 9:30 pm"
#     facts: {"is-member": false, hour: 21.5}
#     expect: {allow: false, because: ["closing"]}
test_visitor_late if {
	answer := policy.decision with input as {"facts": {"is-member": false, "hour": 21.5}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"closing"}
}

# What it allows in "A visitor at 6 pm", nothing these documents follow refuses
# outright in the standard it answers.
test_evening_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"is-member": false,
			"hour": 18,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A member watering at 10 pm",
# nothing these documents follow refuses outright in the standard it answers.
test_member_late_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"is-member": true,
			"hour": 22,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["the-gardens-hours"].decision`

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
