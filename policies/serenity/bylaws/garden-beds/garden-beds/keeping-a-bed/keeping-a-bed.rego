# METADATA
# title: "Keeping a bed"
# description: "Every bed is gardened, and the garden kept clean."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#keeping-a-bed"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "keeping-a-bed"
#     title: "Keeping a bed"
#     comments: "file://./comments.md#keeping-a-bed"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Whoever has a bed"
#     verb: "is"
#     action: "keeping it as they should"
#     facts:
#       - id: "kept-up"
#         type: "yes-no"
#         label: "they keep it up, clean of trash and debris"
#         negative: "they have let it go"
#     requirements:
#       - id: "kept"
#         condition: {match: "all", tests: [{fact: "kept-up", is: true}]}
#         reason: "Each member maintains their bed,
#           and keeps it and the garden clean of trash and debris."
#     standard: "operations.fairgarden.org/policies/resource-keeping"
package handbook.serenity.policies["keeping-a-bed"]

import rego.v1

# METADATA
# title: "Keeping a bed"
# description: >-
#   Whoever has a bed is keeping it as they should only if they keep it up,
#   clean of trash and debris.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "kept-up"
#   standard: "operations.fairgarden.org/policies/resource-keeping"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# kept-up: whether they keep it up, clean of trash and debris; true or false
told_fact("kept-up") := input.facts["kept-up"] if is_boolean(input.facts["kept-up"])

fact_pairs contains ["kept-up", value] if value := told_fact("kept-up")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["kept-up"] if not "kept-up" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they keep it up, clean of trash and debris
met contains "kept" if facts["kept-up"] == true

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
#     kept: "Each member maintains their bed, and keeps it
#       and the garden clean of trash and debris."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
