# METADATA
# title: "No smoking"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#no-smoking"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "no-smoking"
#     title: "No smoking"
#     comments: "file://./comments.md#no-smoking"
#     kind: "permission"
#     topic: "conduct"
#     subject: "Something done in the garden"
#     verb: "is"
#     action: "allowed"
#     facts:
#       - id: "smoking"
#         type: "yes-no"
#         label: "it is smoking or vaping"
#         negative: "it is not smoking or vaping"
#     requirements:
#       - id: "smoking"
#         condition: {match: "all", tests: [{fact: "smoking", is: false}]}
#         reason: "No smoking or vaping of any kind in the Garden."
package handbook.carver.policies["no-smoking"]

import rego.v1

# METADATA
# title: "No smoking"
# description: >-
#   Something done in the garden is allowed only if it is not smoking or vaping.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "smoking"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# smoking: whether it is smoking or vaping; true or false
told_fact("smoking") := input.facts.smoking if is_boolean(input.facts.smoking)

fact_pairs contains ["smoking", value] if value := told_fact("smoking")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["smoking"] if not "smoking" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is not smoking or vaping
met contains "smoking" if facts.smoking == false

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
#   reason_words: {smoking: "No smoking or vaping of any kind in the Garden."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
