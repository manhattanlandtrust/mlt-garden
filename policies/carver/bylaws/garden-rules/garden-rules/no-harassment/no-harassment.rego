# METADATA
# title: "No harassment"
# description: >-
#   The garden is happy, secure and enjoyable, where everyone gardens
#   and socializes peacefully.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#no-harassment"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "no-harassment"
#     title: "No harassment"
#     comments: "file://./comments.md#no-harassment"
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
#     requirements:
#       - id: "respectful"
#         condition: {match: "all", tests: [{fact: "respectful", is: true}]}
#         reason: "Harassment of any kind is not tolerated,
#           and may result in revocation of membership for the season."
package handbook.carver.policies["no-harassment"]

import rego.v1

# METADATA
# title: "No harassment"
# description: >-
#   Something done in the garden is allowed only if it is peaceful
#   and neighborly.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "respectful"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# respectful: whether it is peaceful and neighborly; true or false
told_fact("respectful") := input.facts.respectful if is_boolean(input.facts.respectful)

fact_pairs contains ["respectful", value] if value := told_fact("respectful")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["respectful"] if not "respectful" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is peaceful and neighborly
met contains "respectful" if facts.respectful == true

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
#     respectful: "Harassment of any kind is not tolerated,
#       and may result in revocation of membership for the season."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
