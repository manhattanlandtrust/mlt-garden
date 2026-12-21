# The examples of A complete proposal, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.carver.tests["a-complete-proposal_test"]

import data.handbook.carver.policies["a-complete-proposal"] as policy
import data.org.fairgarden.events.policies["proposal-contents"] as standard
import rego.v1

# Example: A seed-saving workshop, every part answered
# It says what, when, who and how many, it says what it uses and costs,
# it names everyone involved, and what they give, it says what is served,
# sold or collected, and members’ access, and it names every approval it needs.
# The answer should be yes.

# METADATA
# title: "A seed-saving workshop, every part answered"
# custom:
#   example:
#     id: "workshop"
#     title: "A seed-saving workshop, every part answered"
#     facts:
#       "describes-the-activity": true
#       "says-what-it-uses": true
#       "says-who-else": true
#       "says-what-is-sold": true
#       "lists-approvals": true
#     expect: {allow: true}
test_workshop if {
	answer := policy.decision with input as {"facts": {
		"describes-the-activity": true,
		"says-what-it-uses": true,
		"says-who-else": true,
		"says-what-is-sold": true,
		"lists-approvals": true,
	}}
	answer.allow == true
}

# Example: No date given
# It leaves one out, it says what it uses and costs, it names everyone involved,
# and what they give, it says what is served, sold or collected,
# and members’ access, and it names every approval it needs.
# The answer should be no, because of (a).

# METADATA
# title: "No date given"
# custom:
#   example:
#     id: "no-date"
#     title: "No date given"
#     facts:
#       "describes-the-activity": false
#       "says-what-it-uses": true
#       "says-who-else": true
#       "says-what-is-sold": true
#       "lists-approvals": true
#     expect: {allow: false, because: ["what"]}
test_no_date if {
	answer := policy.decision with input as {"facts": {
		"describes-the-activity": false,
		"says-what-it-uses": true,
		"says-who-else": true,
		"says-what-is-sold": true,
		"lists-approvals": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"what"}
}

# Example: No cleanup plan
# It says what, when, who and how many, it leaves that out,
# it names everyone involved, and what they give, it says what is served,
# sold or collected, and members’ access, and it names every approval it needs.
# The answer should be no, because of (b).

# METADATA
# title: "No cleanup plan"
# custom:
#   example:
#     id: "no-cleanup"
#     title: "No cleanup plan"
#     facts:
#       "describes-the-activity": true
#       "says-what-it-uses": false
#       "says-who-else": true
#       "says-what-is-sold": true
#       "lists-approvals": true
#     expect: {allow: false, because: ["uses"]}
test_no_cleanup if {
	answer := policy.decision with input as {"facts": {
		"describes-the-activity": true,
		"says-what-it-uses": false,
		"says-who-else": true,
		"says-what-is-sold": true,
		"lists-approvals": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"uses"}
}

# Example: An unnamed vendor
# It says what, when, who and how many, it says what it uses and costs,
# it leaves someone out, it says what is served, sold or collected,
# and members’ access, and it names every approval it needs.
# The answer should be no, because of (c).

# METADATA
# title: "An unnamed vendor"
# custom:
#   example:
#     id: "vendor"
#     title: "An unnamed vendor"
#     facts:
#       "describes-the-activity": true
#       "says-what-it-uses": true
#       "says-who-else": false
#       "says-what-is-sold": true
#       "lists-approvals": true
#     expect: {allow: false, because: ["who-else"]}
test_vendor if {
	answer := policy.decision with input as {"facts": {
		"describes-the-activity": true,
		"says-what-it-uses": true,
		"says-who-else": false,
		"says-what-is-sold": true,
		"lists-approvals": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"who-else"}
}

# Example: Silent on tickets
# It says what, when, who and how many, it says what it uses and costs,
# it names everyone involved, and what they give, it leaves that out,
# and it names every approval it needs.
# The answer should be no, because of (d).

# METADATA
# title: "Silent on tickets"
# custom:
#   example:
#     id: "tickets"
#     title: "Silent on tickets"
#     facts:
#       "describes-the-activity": true
#       "says-what-it-uses": true
#       "says-who-else": true
#       "says-what-is-sold": false
#       "lists-approvals": true
#     expect: {allow: false, because: ["money"]}
test_tickets if {
	answer := policy.decision with input as {"facts": {
		"describes-the-activity": true,
		"says-what-it-uses": true,
		"says-who-else": true,
		"says-what-is-sold": false,
		"lists-approvals": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"money"}
}

# Example: Amplified music, no permit named
# It says what, when, who and how many, it says what it uses and costs,
# it names everyone involved, and what they give, it says what is served,
# sold or collected, and members’ access, and it leaves one out.
# The answer should be no, because of (e).

# METADATA
# title: "Amplified music, no permit named"
# custom:
#   example:
#     id: "no-permit"
#     title: "Amplified music, no permit named"
#     facts:
#       "describes-the-activity": true
#       "says-what-it-uses": true
#       "says-who-else": true
#       "says-what-is-sold": true
#       "lists-approvals": false
#     expect: {allow: false, because: ["approvals"]}
test_no_permit if {
	answer := policy.decision with input as {"facts": {
		"describes-the-activity": true,
		"says-what-it-uses": true,
		"says-who-else": true,
		"says-what-is-sold": true,
		"lists-approvals": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approvals"}
}

# What it allows in "A seed-saving workshop, every part answered",
# nothing these documents follow refuses outright in the standard it answers.
test_workshop_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"describes-the-activity": true,
			"says-what-it-uses": true,
			"says-who-else": true,
			"says-what-is-sold": true,
			"lists-approvals": true,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["a-complete-proposal"].decision`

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
