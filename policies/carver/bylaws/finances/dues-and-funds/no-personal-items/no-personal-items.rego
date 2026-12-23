# METADATA
# title: "No personal items"
# description: "The garden’s money is for the garden."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#no-personal-items"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "no-personal-items"
#     title: "No personal items"
#     comments: "file://./comments.md#no-personal-items"
#     kind: "permission"
#     topic: "money"
#     subject: "Garden funds"
#     action: "be spent"
#     facts:
#       - id: "personal-item"
#         type: "yes-no"
#         label: "it is for something personal"
#         negative: "it is for the garden"
#     requirements:
#       - id: "garden"
#         condition: {match: "all", tests: [{fact: "personal-item", is: false}]}
#         reason: "Garden funds may not be used for personal items."
#     standard: "finances.fairgarden.org/policies/personal-use"
package handbook.carver.policies["no-personal-items"]

import rego.v1

# METADATA
# title: "No personal items"
# description: "Garden funds may be spent only if it is for the garden."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "personal-item"
#   standard: "finances.fairgarden.org/policies/personal-use"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# personal-item: whether it is for something personal; true or false
told_fact("personal-item") := input.facts["personal-item"] if is_boolean(input.facts["personal-item"])

fact_pairs contains ["personal-item", value] if value := told_fact("personal-item")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["personal-item"] if not "personal-item" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is for the garden
met contains "garden" if facts["personal-item"] == false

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
#   reason_words: {garden: "Garden funds may not be used for personal items."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
