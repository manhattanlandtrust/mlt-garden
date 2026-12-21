# METADATA
# title: "What the garden allows"
# description: "The garden is clean, sober, honest and kind."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#what-the-garden-allows"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "what-the-garden-allows"
#     title: "What the garden allows"
#     comments: "file://./comments.md#what-the-garden-allows"
#     kind: "permission"
#     topic: "conduct"
#     subject: "Something done in the garden"
#     verb: "is"
#     action: "allowed"
#     facts:
#       - id: "litter"
#         type: "yes-no"
#         label: "it dumps trash or garbage"
#         negative: "it leaves no trash"
#       - id: "alcohol"
#         type: "yes-no"
#         label: "it involves alcoholic beverages"
#         negative: "it involves none"
#       - id: "illegal-or-nuisance"
#         type: "yes-no"
#         label: "it involves illicit drugs or gambling"
#         negative: "it involves neither"
#       - id: "stealing"
#         type: "yes-no"
#         label: "it takes what is not theirs"
#         negative: "it takes nothing that is not theirs"
#       - id: "respectful"
#         type: "yes-no"
#         label: "it uses no obscene language"
#         negative: "it uses obscene language"
#     requirements:
#       - id: "no-dumping"
#         condition: {match: "all", tests: [{fact: "litter", is: false}]}
#         reason: "No dumping of trash and garbage."
#       - id: "sober"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "alcohol", is: false}
#             - {fact: "illegal-or-nuisance", is: false}
#         reason: "No alcoholic beverages, illicit drug use or gambling."
#       - id: "honest"
#         condition: {match: "all", tests: [{fact: "stealing", is: false}]}
#         reason: "Stealing is prohibited, including taking garden tools,
#           or vegetables or plants from another member’s area."
#       - id: "clean-speech"
#         condition: {match: "all", tests: [{fact: "respectful", is: true}]}
#         reason: "No obscene language."
#     standard: "operations.fairgarden.org/policies/space-use"
package handbook.serenity.policies["what-the-garden-allows"]

import rego.v1

# METADATA
# title: "What the garden allows"
# description: >-
#   Something done in the garden is allowed only if all of these are true:
#
#   (a) it leaves no trash;
#
#   (b) all of these are true:
#         (i) it involves none;
#         (ii) it involves neither;
#   (c) it takes nothing that is not theirs;
#
#   (d) it uses no obscene language.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "litter"
#     - "alcohol"
#     - "illegal-or-nuisance"
#     - "stealing"
#     - "respectful"
#   standard: "operations.fairgarden.org/policies/space-use"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# litter: whether it dumps trash or garbage; true or false
# alcohol: whether it involves alcoholic beverages; true or false
# illegal-or-nuisance: whether it involves illicit drugs or gambling;
# true or false
# stealing: whether it takes what is not theirs; true or false
# respectful: whether it uses no obscene language; true or false
told_fact("litter") := input.facts.litter if is_boolean(input.facts.litter)

told_fact("alcohol") := input.facts.alcohol if is_boolean(input.facts.alcohol)

told_fact("illegal-or-nuisance") := input.facts["illegal-or-nuisance"] if is_boolean(input.facts["illegal-or-nuisance"])

told_fact("stealing") := input.facts.stealing if is_boolean(input.facts.stealing)

told_fact("respectful") := input.facts.respectful if is_boolean(input.facts.respectful)

fact_pairs contains [id, value] if {
	some id in ["litter", "alcohol", "illegal-or-nuisance", "stealing", "respectful"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["litter", "alcohol", "illegal-or-nuisance", "stealing", "respectful"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it leaves no trash
met contains "no-dumping" if facts.litter == false

# (b) all of these are true:
#       (i) it involves none;
#       (ii) it involves neither
met contains "sober" if {
	facts.alcohol == false
	facts["illegal-or-nuisance"] == false
}

# (c) it takes nothing that is not theirs
met contains "honest" if facts.stealing == false

# (d) it uses no obscene language
met contains "clean-speech" if facts.respectful == true

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     "no-dumping": "No dumping of trash and garbage."
#     sober: "No alcoholic beverages, illicit drug use or gambling."
#     honest: "Stealing is prohibited, including taking garden tools,
#       or vegetables or plants from another member’s area."
#     "clean-speech": "No obscene language."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
