# The examples of An officer in good standing, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["an-officer-in-good-standing_test"]

import data.handbook.carver.policies["an-officer-in-good-standing"] as policy
import data.org.fairgarden.membership.policies["officer-standing"] as standard
import rego.v1

# Example: At eight of ten meetings
# The scheduled meetings they attended is 8 (80%),
# the scheduled meetings held while they served is 10,
# and the scheduled meetings in a row they have missed is 0.
# The answer should be yes.

# METADATA
# title: "At eight of ten meetings"
# custom:
#   example:
#     id: "eight-of-ten"
#     title: "At eight of ten meetings"
#     facts:
#       "meetings-attended": 8
#       "meetings-held": 10
#       "meetings-missed-in-a-row": 0
#     expect: {allow: true}
test_eight_of_ten if {
	answer := policy.decision with input as {"facts": {
		"meetings-attended": 8,
		"meetings-held": 10,
		"meetings-missed-in-a-row": 0,
	}}
	answer.allow == true
}

# Example: At half the meetings
# The scheduled meetings they attended is 5 (50%),
# the scheduled meetings held while they served is 10,
# and the scheduled meetings in a row they have missed is 0.
# The answer should be no.

# METADATA
# title: "At half the meetings"
# custom:
#   example:
#     id: "half"
#     title: "At half the meetings"
#     facts:
#       "meetings-attended": 5
#       "meetings-held": 10
#       "meetings-missed-in-a-row": 0
#     expect: {allow: false, because: ["attendance"]}
test_half if {
	answer := policy.decision with input as {"facts": {
		"meetings-attended": 5,
		"meetings-held": 10,
		"meetings-missed-in-a-row": 0,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"attendance"}
}

# Example: Missed three in a row
# The scheduled meetings they attended is 8 (80%),
# the scheduled meetings held while they served is 10,
# and the scheduled meetings in a row they have missed is 3.
# The answer should be no.

# METADATA
# title: "Missed three in a row"
# custom:
#   example:
#     id: "three-missed"
#     title: "Missed three in a row"
#     facts:
#       "meetings-attended": 8
#       "meetings-held": 10
#       "meetings-missed-in-a-row": 3
#     expect: {allow: false, because: ["attendance"]}
test_three_missed if {
	answer := policy.decision with input as {"facts": {
		"meetings-attended": 8,
		"meetings-held": 10,
		"meetings-missed-in-a-row": 3,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"attendance"}
}

# What it allows in "At eight of ten meetings", nothing these documents follow
# refuses outright in the standard it answers.
test_eight_of_ten_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"meetings-attended": 8,
			"meetings-held": 10,
			"meetings-missed-in-a-row": 0,
		},
		"tenant": "carver",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.carver.policies["an-officer-in-good-standing"].decision`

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
