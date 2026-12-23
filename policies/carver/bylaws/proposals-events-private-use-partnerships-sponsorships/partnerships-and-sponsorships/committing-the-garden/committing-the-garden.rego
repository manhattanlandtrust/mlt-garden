# METADATA
# title: "Committing the garden"
# description: >-
#   Members bring partners to the garden; the garden decides,
#   through both committees.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#committing-the-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "committing-the-garden"
#     title: "Committing the garden"
#     comments: "file://./comments.md#committing-the-garden"
#     kind: "permission"
#     topic: "events"
#     subject: "A member"
#     action: "commit the garden to a partner or sponsor,
#       or use its name for one"
#     facts:
#       - id: "executive-authorized"
#         type: "yes-no"
#         label: "the Executive Committee authorized it"
#         negative: "the Executive Committee did not authorize it"
#       - id: "committee-authorized"
#         type: "yes-no"
#         label: "the Special Projects Committee authorized it"
#         negative: "the Special Projects Committee did not authorize it"
#     requirements:
#       - id: "executive-authorized"
#         condition:
#           match: "all"
#           tests: [{fact: "executive-authorized", is: true}]
#         reason: "Nobody enters into an agreement, makes a commitment,
#           promises access or benefits, uses the garden’s name or identity,
#           or says a partnership is approved, without authorization from the
#           Executive Committee."
#       - id: "committee-authorized"
#         condition:
#           match: "all"
#           tests: [{fact: "committee-authorized", is: true}]
#         reason: "The Special Projects Committee authorizes it too."
package handbook.carver.policies["committing-the-garden"]

import rego.v1

# METADATA
# title: "Committing the garden"
# description: >-
#   A member may commit the garden to a partner or sponsor,
#   or use its name for one only if all of these are true:
#
#   (a) the Executive Committee authorized it;
#
#   (b) the Special Projects Committee authorized it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "events"
#   facts:
#     - "executive-authorized"
#     - "committee-authorized"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# executive-authorized: whether the Executive Committee authorized it;
# true or false
# committee-authorized: whether the Special Projects Committee authorized it;
# true or false
told_fact("executive-authorized") := input.facts["executive-authorized"] if {
	is_boolean(input.facts["executive-authorized"])
}

told_fact("committee-authorized") := input.facts["committee-authorized"] if {
	is_boolean(input.facts["committee-authorized"])
}

fact_pairs contains [id, value] if {
	some id in ["executive-authorized", "committee-authorized"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["executive-authorized", "committee-authorized"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the Executive Committee authorized it
met contains "executive-authorized" if facts["executive-authorized"] == true

# (b) the Special Projects Committee authorized it
met contains "committee-authorized" if facts["committee-authorized"] == true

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
#     "executive-authorized": "Nobody enters into an agreement,
#       makes a commitment, promises access or benefits,
#       uses the garden’s name or identity, or says a partnership is approved,
#       without authorization from the Executive Committee."
#     "committee-authorized": "The Special Projects Committee authorizes
#       it too."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
