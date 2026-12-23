# METADATA
# title: "Getting help with duties"
# description: >-
#   Nobody’s part goes undone, and nobody carries on alone when they cannot.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#getting-help-with-duties"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "getting-help-with-duties"
#     title: "Getting help with duties"
#     comments: "file://./comments.md#getting-help-with-duties"
#     kind: "permission"
#     topic: "membership"
#     subject: "A member who is unable to fulfill their duties"
#     action: "leave them for a while"
#     facts:
#       - id: "executive-told"
#         type: "yes-no"
#         label: "they told a member of the executive committee"
#         negative: "they told nobody on the executive committee"
#       - id: "help-found"
#         type: "yes-no"
#         label: "another member is helping out temporarily"
#         negative: "nobody is helping out"
#     requirements:
#       - id: "executive-told"
#         condition: {match: "all", tests: [{fact: "executive-told", is: true}]}
#         reason: "They notify a member of the executive committee."
#       - id: "help-found"
#         condition: {match: "all", tests: [{fact: "help-found", is: true}]}
#         reason: "They enlist the support of another member
#           who is willing to help out temporarily."
package handbook.serenity.policies["getting-help-with-duties"]

import rego.v1

# METADATA
# title: "Getting help with duties"
# description: >-
#   A member who is unable to fulfill their duties may leave them for a
#   while only if all of these are true:
#
#   (a) they told a member of the executive committee;
#
#   (b) another member is helping out temporarily.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "executive-told"
#     - "help-found"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# executive-told: whether they told a member of the executive committee;
# true or false
# help-found: whether another member is helping out temporarily; true or false
told_fact("executive-told") := input.facts["executive-told"] if is_boolean(input.facts["executive-told"])

told_fact("help-found") := input.facts["help-found"] if is_boolean(input.facts["help-found"])

fact_pairs contains [id, value] if {
	some id in ["executive-told", "help-found"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["executive-told", "help-found"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they told a member of the executive committee
met contains "executive-told" if facts["executive-told"] == true

# (b) another member is helping out temporarily
met contains "help-found" if facts["help-found"] == true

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
#     "executive-told": "They notify a member of the executive committee."
#     "help-found": "They enlist the support of another member
#       who is willing to help out temporarily."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
