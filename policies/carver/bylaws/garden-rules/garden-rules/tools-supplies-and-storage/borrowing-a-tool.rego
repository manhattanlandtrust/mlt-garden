# METADATA
# title: "Borrowing a tool"
# description: "The shared tools are there for everyone, every time."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#borrowing-a-tool"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "borrowing-a-tool"
#     title: "Borrowing a tool"
#     comments: "file://./comments.md#borrowing-a-tool"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A tool"
#     action: "be taken from the garden"
#     facts:
#       - id: "cleared"
#         type: "yes-no"
#         label: "they had permission first"
#         negative: "they did not ask"
#     requirements:
#       - id: "permission"
#         condition: {match: "all", tests: [{fact: "cleared", is: true}]}
#         reason: "Tools may not be removed from the garden without prior
#           permission; shared tools go back to the shed after use,
#           where they were found."
#     standard: "operations.fairgarden.org/policies/resource-lending"
package handbook.carver.policies["borrowing-a-tool"]

import rego.v1

# METADATA
# title: "Borrowing a tool"
# description: >-
#   A tool may be taken from the garden only if they had permission first.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "cleared"
#   standard: "operations.fairgarden.org/policies/resource-lending"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# cleared: whether they had permission first; true or false
told_fact("cleared") := input.facts.cleared if is_boolean(input.facts.cleared)

fact_pairs contains ["cleared", value] if value := told_fact("cleared")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["cleared"] if not "cleared" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they had permission first
met contains "permission" if facts.cleared == true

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
#     permission: "Tools may not be removed from the garden without prior
#       permission; shared tools go back to the shed after use,
#       where they were found."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
