# METADATA
# title: "Nominating an officer"
# description: "Anyone in good standing can stand, or put someone forward."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#nominating-an-officer"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "nominating-an-officer"
#     title: "Nominating an officer"
#     comments: "file://./comments.md#nominating-an-officer"
#     kind: "permission"
#     topic: "officers"
#     subject: "A nomination for an officer position"
#     action: "stand"
#     facts:
#       - id: "candidate-may-serve"
#         type: "yes-no"
#         label: "the nominee is a member in good standing"
#         negative: "the nominee is not"
#       - id: "nominated"
#         type: "yes-no"
#         label: "a member in good standing nominated them"
#         negative: "nobody in good standing did"
#     requirements:
#       - id: "standing"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "candidate-may-serve", is: true}
#             - {fact: "nominated", is: true}
#         reason: "Any member in good standing may nominate themselves,
#           or another member in good standing."
#     standard: "meetings.fairgarden.org/policies/nominations"
package handbook.carver.policies["nominating-an-officer"]

import rego.v1

# METADATA
# title: "Nominating an officer"
# description: >-
#   A nomination for an officer position may stand only
#   if all of these are true:
#     (i) the nominee is a member in good standing;
#     (ii) a member in good standing nominated them.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "candidate-may-serve"
#     - "nominated"
#   standard: "meetings.fairgarden.org/policies/nominations"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# candidate-may-serve: whether the nominee is a member in good standing;
# true or false
# nominated: whether a member in good standing nominated them; true or false
told_fact("candidate-may-serve") := input.facts["candidate-may-serve"] if is_boolean(input.facts["candidate-may-serve"])

told_fact("nominated") := input.facts.nominated if is_boolean(input.facts.nominated)

fact_pairs contains [id, value] if {
	some id in ["candidate-may-serve", "nominated"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["candidate-may-serve", "nominated"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) the nominee is a member in good standing;
#       (ii) a member in good standing nominated them
met contains "standing" if {
	facts["candidate-may-serve"] == true
	facts.nominated == true
}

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
#     standing: "Any member in good standing may nominate themselves,
#       or another member in good standing."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
