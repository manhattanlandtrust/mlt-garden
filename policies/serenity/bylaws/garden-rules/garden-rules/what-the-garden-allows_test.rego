# The examples of What the garden allows, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.serenity.tests["what-the-garden-allows_test"]

import data.handbook.serenity.policies["what-the-garden-allows"] as policy
import data.org.fairgarden.operations.policies["space-use"] as standard
import rego.v1

# Example: Weeding on a Saturday
# It leaves no trash, it involves no alcoholic beverages,
# it involves no illicit drugs, it is not gambling,
# it takes nothing that is not theirs, and nobody uses obscene language.
# The answer should be yes.

# METADATA
# title: "Weeding on a Saturday"
# custom:
#   example:
#     id: "weeding"
#     title: "Weeding on a Saturday"
#     facts:
#       clean: true
#       sober: true
#       "drug-free": true
#       "no-wager": true
#       honest: true
#       "clean-speech": true
#     expect: {allow: true}
test_weeding if {
	answer := policy.decision with input as {"facts": {
		"clean": true,
		"sober": true,
		"drug-free": true,
		"no-wager": true,
		"honest": true,
		"clean-speech": true,
	}}
	answer.allow == true
}

# Example: A bag of garbage over the fence
# It dumps trash or garbage, it involves no alcoholic beverages,
# it involves no illicit drugs, it is not gambling,
# it takes nothing that is not theirs, and nobody uses obscene language.
# The answer should be no, because of (a).

# METADATA
# title: "A bag of garbage over the fence"
# custom:
#   example:
#     id: "dumping"
#     title: "A bag of garbage over the fence"
#     facts:
#       clean: false
#       sober: true
#       "drug-free": true
#       "no-wager": true
#       honest: true
#       "clean-speech": true
#     expect: {allow: false, because: ["clean"]}
test_dumping if {
	answer := policy.decision with input as {"facts": {
		"clean": false,
		"sober": true,
		"drug-free": true,
		"no-wager": true,
		"honest": true,
		"clean-speech": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"clean"}
}

# Example: A beer on the bench
# It leaves no trash, it involves alcoholic beverages,
# it involves no illicit drugs, it is not gambling,
# it takes nothing that is not theirs, and nobody uses obscene language.
# The answer should be no, because of (b).

# METADATA
# title: "A beer on the bench"
# custom:
#   example:
#     id: "beer"
#     title: "A beer on the bench"
#     facts:
#       clean: true
#       sober: false
#       "drug-free": true
#       "no-wager": true
#       honest: true
#       "clean-speech": true
#     expect: {allow: false, because: ["sober"]}
test_beer if {
	answer := policy.decision with input as {"facts": {
		"clean": true,
		"sober": false,
		"drug-free": true,
		"no-wager": true,
		"honest": true,
		"clean-speech": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"sober"}
}

# Example: Illicit drugs behind the shed
# It leaves no trash, it involves no alcoholic beverages,
# it involves illicit drugs, it is not gambling, it takes nothing
# that is not theirs, and nobody uses obscene language.
# The answer should be no, because of (c).

# METADATA
# title: "Illicit drugs behind the shed"
# custom:
#   example:
#     id: "drugs"
#     title: "Illicit drugs behind the shed"
#     facts:
#       clean: true
#       sober: true
#       "drug-free": false
#       "no-wager": true
#       honest: true
#       "clean-speech": true
#     expect: {allow: false, because: ["drug-free"]}
test_drugs if {
	answer := policy.decision with input as {"facts": {
		"clean": true,
		"sober": true,
		"drug-free": false,
		"no-wager": true,
		"honest": true,
		"clean-speech": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"drug-free"}
}

# Example: A card game for money
# It leaves no trash, it involves no alcoholic beverages,
# it involves no illicit drugs, it is gambling, it takes nothing
# that is not theirs, and nobody uses obscene language.
# The answer should be no, because of (d).

# METADATA
# title: "A card game for money"
# custom:
#   example:
#     id: "cards"
#     title: "A card game for money"
#     facts:
#       clean: true
#       sober: true
#       "drug-free": true
#       "no-wager": false
#       honest: true
#       "clean-speech": true
#     expect: {allow: false, because: ["no-wager"]}
test_cards if {
	answer := policy.decision with input as {"facts": {
		"clean": true,
		"sober": true,
		"drug-free": true,
		"no-wager": false,
		"honest": true,
		"clean-speech": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-wager"}
}

# Example: Picking a neighbor’s tomatoes
# It leaves no trash, it involves no alcoholic beverages,
# it involves no illicit drugs, it is not gambling, it takes what is not theirs,
# and nobody uses obscene language.
# The answer should be no, because of (e).

# METADATA
# title: "Picking a neighbor’s tomatoes"
# custom:
#   example:
#     id: "tomatoes"
#     title: "Picking a neighbor’s tomatoes"
#     facts:
#       clean: true
#       sober: true
#       "drug-free": true
#       "no-wager": true
#       honest: false
#       "clean-speech": true
#     expect: {allow: false, because: ["honest"]}
test_tomatoes if {
	answer := policy.decision with input as {"facts": {
		"clean": true,
		"sober": true,
		"drug-free": true,
		"no-wager": true,
		"honest": false,
		"clean-speech": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"honest"}
}

# Example: Swearing at a neighbor
# It leaves no trash, it involves no alcoholic beverages,
# it involves no illicit drugs, it is not gambling,
# it takes nothing that is not theirs, and someone uses obscene language.
# The answer should be no, because of (f).

# METADATA
# title: "Swearing at a neighbor"
# custom:
#   example:
#     id: "swearing"
#     title: "Swearing at a neighbor"
#     facts:
#       clean: true
#       sober: true
#       "drug-free": true
#       "no-wager": true
#       honest: true
#       "clean-speech": false
#     expect: {allow: false, because: ["clean-speech"]}
test_swearing if {
	answer := policy.decision with input as {"facts": {
		"clean": true,
		"sober": true,
		"drug-free": true,
		"no-wager": true,
		"honest": true,
		"clean-speech": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"clean-speech"}
}

# What it allows in "Weeding on a Saturday", nothing these documents follow
# refuses outright in the standard it answers.
test_weeding_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {
		"facts": {
			"clean": true,
			"sober": true,
			"drug-free": true,
			"no-wager": true,
			"honest": true,
			"clean-speech": true,
		},
		"tenant": "serenity",
	}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.serenity.policies["what-the-garden-allows"].decision`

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
