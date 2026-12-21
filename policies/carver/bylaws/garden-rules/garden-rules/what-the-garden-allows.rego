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
#       - id: "respectful"
#         type: "yes-no"
#         label: "it is peaceful and neighborly"
#         negative: "it is harassment"
#       - id: "smoking"
#         type: "yes-no"
#         label: "it is smoking or vaping"
#         negative: "it is not"
#       - id: "alcohol"
#         type: "yes-no"
#         label: "it involves alcohol"
#         negative: "it involves none"
#       - id: "illegal-or-nuisance"
#         type: "yes-no"
#         label: "it involves drugs or an illegal plant"
#         negative: "it involves neither"
#     requirements:
#       - id: "kind"
#         condition: {match: "all", tests: [{fact: "respectful", is: true}]}
#         reason: "No harassment of any kind, which may result in revocation for
#           the season."
#       - id: "smoke-free"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "smoking", is: false}
#             - {fact: "alcohol", is: false}
#             - {fact: "illegal-or-nuisance", is: false}
#         reason: "No smoking or vaping of any kind;
#           and using alcohol or drugs, or growing any illegal substance,
#           is grounds for suspension for two weeks."
#     standard: "operations.fairgarden.org/policies/space-use"
package handbook.carver.policies["what-the-garden-allows"]

import rego.v1

# METADATA
# title: "What the garden allows"
# description: >-
#   Something done in the garden is allowed only if all of these are true:
#
#   (a) it is peaceful and neighborly;
#
#   (b) all of these are true:
#         (i) it is not;
#         (ii) it involves none;
#         (iii) it involves neither.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "respectful"
#     - "smoking"
#     - "alcohol"
#     - "illegal-or-nuisance"
#   standard: "operations.fairgarden.org/policies/space-use"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# respectful: whether it is peaceful and neighborly; true or false
# smoking: whether it is smoking or vaping; true or false
# alcohol: whether it involves alcohol; true or false
# illegal-or-nuisance: whether it involves drugs or an illegal plant;
# true or false
told_fact("respectful") := input.facts.respectful if is_boolean(input.facts.respectful)

told_fact("smoking") := input.facts.smoking if is_boolean(input.facts.smoking)

told_fact("alcohol") := input.facts.alcohol if is_boolean(input.facts.alcohol)

told_fact("illegal-or-nuisance") := input.facts["illegal-or-nuisance"] if is_boolean(input.facts["illegal-or-nuisance"])

fact_pairs contains [id, value] if {
	some id in ["respectful", "smoking", "alcohol", "illegal-or-nuisance"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["respectful", "smoking", "alcohol", "illegal-or-nuisance"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is peaceful and neighborly
met contains "kind" if facts.respectful == true

# (b) all of these are true:
#       (i) it is not;
#       (ii) it involves none;
#       (iii) it involves neither
met contains "smoke-free" if {
	facts.smoking == false
	facts.alcohol == false
	facts["illegal-or-nuisance"] == false
}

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
#     kind: "No harassment of any kind, which may result in revocation for
#       the season."
#     "smoke-free": "No smoking or vaping of any kind;
#       and using alcohol or drugs, or growing any illegal substance,
#       is grounds for suspension for two weeks."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
