# METADATA
# title: "What the garden allows"
# description: >-
#   The garden is happy, secure and enjoyable, where everyone gardens
#   and socializes peacefully.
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
#       - id: "neighborly"
#         type: "yes-no"
#         label: "it is peaceful and neighborly"
#         negative: "it is harassment"
#         policy: "no-harassment"
#       - id: "smoke-free"
#         type: "yes-no"
#         label: "nobody smokes or vapes"
#         negative: "someone smokes or vapes"
#         policy: "no-smoking"
#       - id: "sober"
#         type: "yes-no"
#         label: "it involves no alcohol, drugs or illegal plants"
#         negative: "it involves alcohol, drugs or an illegal plant"
#         policy: "no-alcohol-or-drugs"
#     requirements:
#       - id: "neighborly"
#         condition: {match: "all", tests: [{fact: "neighborly", is: true}]}
#         reason: "Harassment of any kind is not tolerated."
#       - id: "smoke-free"
#         condition: {match: "all", tests: [{fact: "smoke-free", is: true}]}
#         reason: "No smoking or vaping of any kind."
#       - id: "sober"
#         condition: {match: "all", tests: [{fact: "sober", is: true}]}
#         reason: "No alcohol or drugs, and no growing of any
#           illegal substance."
#     standard: "operations.fairgarden.org/policies/space-use"
package handbook.carver.policies["what-the-garden-allows"]

import data.handbook.carver.policies["no-alcohol-or-drugs"] as no_alcohol_or_drugs
import data.handbook.carver.policies["no-harassment"] as no_harassment
import data.handbook.carver.policies["no-smoking"] as no_smoking
import rego.v1

# METADATA
# title: "What the garden allows"
# description: >-
#   Something done in the garden is allowed only if all of these are true:
#
#   (a) it is peaceful and neighborly;
#
#   (b) nobody smokes or vapes;
#
#   (c) it involves no alcohol, drugs or illegal plants.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "neighborly"
#     - "smoke-free"
#     - "sober"
#   answered_by:
#     neighborly: "no-harassment"
#     smoke-free: "no-smoking"
#     sober: "no-alcohol-or-drugs"
#   standard: "operations.fairgarden.org/policies/space-use"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# neighborly: whether it is peaceful and neighborly; true or false
# smoke-free: whether nobody smokes or vapes; true or false
# sober: whether it involves no alcohol, drugs or illegal plants; true or false
told_fact("neighborly") := input.facts.neighborly if is_boolean(input.facts.neighborly)

told_fact("smoke-free") := input.facts["smoke-free"] if is_boolean(input.facts["smoke-free"])

told_fact("sober") := input.facts.sober if is_boolean(input.facts.sober)

fact_pairs contains [id, value] if {
	some id in ["neighborly", "smoke-free", "sober"]
	value := told_fact(id)
}

# Not told: what no-harassment answers, asked with the same facts,
# when it has every one it needs.
fact_pairs contains ["neighborly", no_harassment.decision.allow] if {
	not told_yes_no("neighborly")
	count(no_harassment.decision.missing) == 0
}

# Not told: what no-smoking answers, asked with the same facts,
# when it has every one it needs.
fact_pairs contains ["smoke-free", no_smoking.decision.allow] if {
	not told_yes_no("smoke-free")
	count(no_smoking.decision.missing) == 0
}

# Not told: what no-alcohol-or-drugs answers, asked with the same facts,
# when it has every one it needs.
fact_pairs contains ["sober", no_alcohol_or_drugs.decision.allow] if {
	not told_yes_no("sober")
	count(no_alcohol_or_drugs.decision.missing) == 0
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Whether a fact was told as true or false.
told_yes_no(id) if is_boolean(input.facts[id])

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["neighborly", "smoke-free", "sober"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is peaceful and neighborly
met contains "neighborly" if facts.neighborly == true

# (b) nobody smokes or vapes
met contains "smoke-free" if facts["smoke-free"] == true

# (c) it involves no alcohol, drugs or illegal plants
met contains "sober" if facts.sober == true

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
#     neighborly: "Harassment of any kind is not tolerated."
#     "smoke-free": "No smoking or vaping of any kind."
#     sober: "No alcohol or drugs, and no growing of any illegal substance."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
