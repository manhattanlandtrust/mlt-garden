# METADATA
# title: "Guests in the garden"
# description: "Every guest has a member who answers for them."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#guests-in-the-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "guests-in-the-garden"
#     title: "Guests in the garden"
#     comments: "file://./comments.md#guests-in-the-garden"
#     kind: "permission"
#     topic: "safety"
#     subject: "A guest or visitor"
#     action: "enter the garden"
#     facts:
#       - id: "accompanied-by-member"
#         type: "yes-no"
#         label: "a member is with them"
#         negative: "no member is with them"
#     requirements:
#       - id: "accompanied"
#         condition:
#           match: "all"
#           tests: [{fact: "accompanied-by-member", is: true}]
#         reason: "Only when accompanied by a member,
#           who is responsible for their conduct; guests follow all the rules."
#     standard: "operations.fairgarden.org/policies/guests"
package handbook.carver.policies["guests-in-the-garden"]

import rego.v1

# METADATA
# title: "Guests in the garden"
# description: >-
#   A guest or visitor may enter the garden only if a member is with them.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "safety"
#   facts:
#     - "accompanied-by-member"
#   standard: "operations.fairgarden.org/policies/guests"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# accompanied-by-member: whether a member is with them; true or false
told_fact("accompanied-by-member") := input.facts["accompanied-by-member"] if {
	is_boolean(input.facts["accompanied-by-member"])
}

fact_pairs contains ["accompanied-by-member", value] if value := told_fact("accompanied-by-member")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["accompanied-by-member"] if not "accompanied-by-member" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) a member is with them
met contains "accompanied" if facts["accompanied-by-member"] == true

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
#     accompanied: "Only when accompanied by a member,
#       who is responsible for their conduct; guests follow all the rules."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
