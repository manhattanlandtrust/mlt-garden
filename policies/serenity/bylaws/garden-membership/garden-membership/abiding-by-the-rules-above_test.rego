# The examples of Keeping to the rules above the garden’s own, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["abiding-by-the-rules-above_test"]

import data.handbook.serenity.policies["abiding-by-the-rules-above"] as policy
import data.org.fairgarden.procedure.policies.compliance as standard
import rego.v1

# Example: Weeding a bed on a Saturday
# It keeps to the by-laws and the garden rules and it keeps to the TPL Garden
# License Agreement.
# The answer should be yes.

# METADATA
# title: "Weeding a bed on a Saturday"
# custom:
#   example:
#     id: "weeding"
#     title: "Weeding a bed on a Saturday"
#     facts: {"keeps-the-bylaws": true, "keeps-the-license": true}
#     expect: {allow: true}
test_weeding if {
	answer := policy.decision with input as {"facts": {"keeps-the-bylaws": true, "keeps-the-license": true}}
	answer.allow == true
}

# Example: Gambling in the garden
# It goes against them and it keeps to the TPL Garden License Agreement.
# The answer should be no, because of (a).

# METADATA
# title: "Gambling in the garden"
# custom:
#   example:
#     id: "against"
#     title: "Gambling in the garden"
#     facts: {"keeps-the-bylaws": false, "keeps-the-license": true}
#     expect: {allow: false, because: ["bylaws"]}
test_against if {
	answer := policy.decision with input as {"facts": {"keeps-the-bylaws": false, "keeps-the-license": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"bylaws"}
}

# Example: The gate locked through the public hours
# It keeps to the by-laws and the garden rules and it goes against it.
# The answer should be no, because of (b).

# METADATA
# title: "The gate locked through the public hours"
# custom:
#   example:
#     id: "locked"
#     title: "The gate locked through the public hours"
#     facts: {"keeps-the-bylaws": true, "keeps-the-license": false}
#     expect: {allow: false, because: ["license"]}
test_locked if {
	answer := policy.decision with input as {"facts": {"keeps-the-bylaws": true, "keeps-the-license": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"license"}
}

# What it allows in "Weeding a bed on a Saturday",
# nothing these documents follow refuses outright in the standard it answers.
test_weeding_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"keeps-the-bylaws": true,
			"keeps-the-license": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["abiding-by-the-rules-above"].decision`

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
