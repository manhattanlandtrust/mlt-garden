# METADATA
# title: "Children in the garden"
# description: "Children are welcome, with a member watching them."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#children-in-the-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "children-in-the-garden"
#     title: "Children in the garden"
#     comments: "file://./comments.md#children-in-the-garden"
#     kind: "permission"
#     topic: "safety"
#     subject: "A child"
#     action: "be in the garden"
#     facts:
#       - id: "adult-supervising"
#         type: "yes-no"
#         label: "a member is supervising them"
#         negative: "no member is supervising them"
#     requirements:
#       - id: "supervised"
#         condition:
#           match: "all"
#           tests: [{fact: "adult-supervising", is: true}]
#         reason: "Only with a member, who supervises them at all times."
#     standard: "operations.fairgarden.org/policies/children"
package handbook.carver.policies["children-in-the-garden"]

import rego.v1

# METADATA
# title: "Children in the garden"
# description: >-
#   A child may be in the garden only if a member is supervising them.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "safety"
#   facts:
#     - "adult-supervising"
#   standard: "operations.fairgarden.org/policies/children"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# adult-supervising: whether a member is supervising them; true or false
told_fact("adult-supervising") := input.facts["adult-supervising"] if is_boolean(input.facts["adult-supervising"])

fact_pairs contains ["adult-supervising", value] if value := told_fact("adult-supervising")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["adult-supervising"] if not "adult-supervising" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) a member is supervising them
met contains "supervised" if facts["adult-supervising"] == true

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
#     supervised: "Only with a member, who supervises them at all times."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
