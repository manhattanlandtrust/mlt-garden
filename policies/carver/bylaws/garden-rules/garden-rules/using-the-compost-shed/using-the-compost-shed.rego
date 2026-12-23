# METADATA
# title: "Using the compost shed"
# description: "Compost is made safely, by people who know how."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#using-the-compost-shed"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "using-the-compost-shed"
#     title: "Using the compost shed"
#     comments: "file://./comments.md#using-the-compost-shed"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A member"
#     action: "use the compost shed"
#     facts:
#       - id: "compost-trained"
#         type: "yes-no"
#         label: "they completed Compost Training"
#         negative: "they have not"
#     requirements:
#       - id: "trained"
#         condition:
#           match: "all"
#           tests: [{fact: "compost-trained", is: true}]
#         reason: "Only after Compost Training; everyone keeps to the posted
#           guidelines for the compost sheds and debris bins,
#           and the rules for food scraps."
#     standard: "operations.fairgarden.org/policies/compost"
package handbook.carver.policies["using-the-compost-shed"]

import rego.v1

# METADATA
# title: "Using the compost shed"
# description: >-
#   A member may use the compost shed only if they completed Compost Training.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "compost-trained"
#   standard: "operations.fairgarden.org/policies/compost"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# compost-trained: whether they completed Compost Training; true or false
told_fact("compost-trained") := input.facts["compost-trained"] if is_boolean(input.facts["compost-trained"])

fact_pairs contains ["compost-trained", value] if value := told_fact("compost-trained")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["compost-trained"] if not "compost-trained" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they completed Compost Training
met contains "trained" if facts["compost-trained"] == true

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
#     trained: "Only after Compost Training; everyone keeps to the posted
#       guidelines for the compost sheds and debris bins,
#       and the rules for food scraps."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
