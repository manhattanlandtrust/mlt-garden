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
#       - id: "clean"
#         type: "yes-no"
#         label: "it leaves no trash"
#         negative: "it dumps trash or garbage"
#         policy: "no-dumping"
#       - id: "sober"
#         type: "yes-no"
#         label: "it involves no alcoholic beverages"
#         negative: "it involves alcoholic beverages"
#         policy: "no-alcohol"
#       - id: "drug-free"
#         type: "yes-no"
#         label: "it involves no illicit drugs"
#         negative: "it involves illicit drugs"
#         policy: "no-illicit-drugs"
#       - id: "no-wager"
#         type: "yes-no"
#         label: "it is not gambling"
#         negative: "it is gambling"
#         policy: "no-gambling"
#       - id: "honest"
#         type: "yes-no"
#         label: "it takes nothing that is not theirs"
#         negative: "it takes what is not theirs"
#         policy: "no-stealing"
#       - id: "clean-speech"
#         type: "yes-no"
#         label: "nobody uses obscene language"
#         negative: "someone uses obscene language"
#         policy: "no-obscene-language"
#     requirements:
#       - id: "clean"
#         condition: {match: "all", tests: [{fact: "clean", is: true}]}
#         reason: "No dumping of trash and garbage."
#       - id: "sober"
#         condition: {match: "all", tests: [{fact: "sober", is: true}]}
#         reason: "No alcoholic beverages."
#       - id: "drug-free"
#         condition: {match: "all", tests: [{fact: "drug-free", is: true}]}
#         reason: "No illicit drug use."
#       - id: "no-wager"
#         condition: {match: "all", tests: [{fact: "no-wager", is: true}]}
#         reason: "No gambling."
#       - id: "honest"
#         condition: {match: "all", tests: [{fact: "honest", is: true}]}
#         reason: "No stealing."
#       - id: "clean-speech"
#         condition: {match: "all", tests: [{fact: "clean-speech", is: true}]}
#         reason: "No obscene language."
#     standard: "operations.fairgarden.org/policies/space-use"
package handbook.serenity.policies["what-the-garden-allows"]

import data.handbook.serenity.policies["no-alcohol"] as no_alcohol
import data.handbook.serenity.policies["no-dumping"] as no_dumping
import data.handbook.serenity.policies["no-gambling"] as no_gambling
import data.handbook.serenity.policies["no-illicit-drugs"] as no_illicit_drugs
import data.handbook.serenity.policies["no-obscene-language"] as no_obscene_language
import data.handbook.serenity.policies["no-stealing"] as no_stealing
import rego.v1

# METADATA
# title: "What the garden allows"
# description: >-
#   Something done in the garden is allowed only if all of these are true:
#
#   (a) it leaves no trash;
#
#   (b) it involves no alcoholic beverages;
#
#   (c) it involves no illicit drugs;
#
#   (d) it is not gambling;
#
#   (e) it takes nothing that is not theirs;
#
#   (f) nobody uses obscene language.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "clean"
#     - "sober"
#     - "drug-free"
#     - "no-wager"
#     - "honest"
#     - "clean-speech"
#   answered_by:
#     clean: "no-dumping"
#     sober: "no-alcohol"
#     drug-free: "no-illicit-drugs"
#     no-wager: "no-gambling"
#     honest: "no-stealing"
#     clean-speech: "no-obscene-language"
#   standard: "operations.fairgarden.org/policies/space-use"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# clean: whether it leaves no trash; true or false
# sober: whether it involves no alcoholic beverages; true or false
# drug-free: whether it involves no illicit drugs; true or false
# no-wager: whether it is not gambling; true or false
# honest: whether it takes nothing that is not theirs; true or false
# clean-speech: whether nobody uses obscene language; true or false
told_fact("clean") := input.facts.clean if is_boolean(input.facts.clean)

told_fact("sober") := input.facts.sober if is_boolean(input.facts.sober)

told_fact("drug-free") := input.facts["drug-free"] if is_boolean(input.facts["drug-free"])

told_fact("no-wager") := input.facts["no-wager"] if is_boolean(input.facts["no-wager"])

told_fact("honest") := input.facts.honest if is_boolean(input.facts.honest)

told_fact("clean-speech") := input.facts["clean-speech"] if is_boolean(input.facts["clean-speech"])

fact_pairs contains [id, value] if {
	some id in ["clean", "sober", "drug-free", "no-wager", "honest", "clean-speech"]
	value := told_fact(id)
}

# Not told: what no-dumping answers, asked with the same facts,
# when it has every one it needs.
fact_pairs contains ["clean", no_dumping.decision.allow] if {
	not told_yes_no("clean")
	count(no_dumping.decision.missing) == 0
}

# Not told: what no-alcohol answers, asked with the same facts,
# when it has every one it needs.
fact_pairs contains ["sober", no_alcohol.decision.allow] if {
	not told_yes_no("sober")
	count(no_alcohol.decision.missing) == 0
}

# Not told: what no-illicit-drugs answers, asked with the same facts,
# when it has every one it needs.
fact_pairs contains ["drug-free", no_illicit_drugs.decision.allow] if {
	not told_yes_no("drug-free")
	count(no_illicit_drugs.decision.missing) == 0
}

# Not told: what no-gambling answers, asked with the same facts,
# when it has every one it needs.
fact_pairs contains ["no-wager", no_gambling.decision.allow] if {
	not told_yes_no("no-wager")
	count(no_gambling.decision.missing) == 0
}

# Not told: what no-stealing answers, asked with the same facts,
# when it has every one it needs.
fact_pairs contains ["honest", no_stealing.decision.allow] if {
	not told_yes_no("honest")
	count(no_stealing.decision.missing) == 0
}

# Not told: what no-obscene-language answers, asked with the same facts,
# when it has every one it needs.
fact_pairs contains ["clean-speech", no_obscene_language.decision.allow] if {
	not told_yes_no("clean-speech")
	count(no_obscene_language.decision.missing) == 0
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Whether a fact was told as true or false.
told_yes_no(id) if is_boolean(input.facts[id])

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["clean", "sober", "drug-free", "no-wager", "honest", "clean-speech"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it leaves no trash
met contains "clean" if facts.clean == true

# (b) it involves no alcoholic beverages
met contains "sober" if facts.sober == true

# (c) it involves no illicit drugs
met contains "drug-free" if facts["drug-free"] == true

# (d) it is not gambling
met contains "no-wager" if facts["no-wager"] == true

# (e) it takes nothing that is not theirs
met contains "honest" if facts.honest == true

# (f) nobody uses obscene language
met contains "clean-speech" if facts["clean-speech"] == true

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
#     clean: "No dumping of trash and garbage."
#     sober: "No alcoholic beverages."
#     "drug-free": "No illicit drug use."
#     "no-wager": "No gambling."
#     honest: "No stealing."
#     "clean-speech": "No obscene language."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
