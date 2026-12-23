# METADATA
# title: "Setting a cure period"
# description: "Everyone gets time to put a problem right, as much as it takes."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#setting-a-cure-period"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "setting-a-cure-period"
#     title: "Setting a cure period"
#     comments: "file://./comments.md#setting-a-cure-period"
#     kind: "permission"
#     topic: "grievances"
#     subject: "A cure period"
#     action: "be set"
#     facts:
#       - id: "set-by-the-members"
#         type: "yes-no"
#         label: "the Garden Membership decided on it,
#           for the nature of the problem"
#         negative: "somebody else set it"
#     requirements:
#       - id: "set-by-the-members"
#         condition:
#           match: "all"
#           tests: [{fact: "set-by-the-members", is: true}]
#         reason: "It is up to the Garden Membership to decide on a cure period
#           for the member to correct the problem,
#           depending on the nature of the problem."
#     covers: "when-rules-are-broken"
package handbook.serenity.policies["setting-a-cure-period"]

import rego.v1

# METADATA
# title: "Setting a cure period"
# description: >-
#   A cure period may be set only if the Garden Membership decided on it,
#   for the nature of the problem.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "grievances"
#   facts:
#     - "set-by-the-members"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# set-by-the-members: whether the Garden Membership decided on it,
# for the nature of the problem; true or false
told_fact("set-by-the-members") := input.facts["set-by-the-members"] if is_boolean(input.facts["set-by-the-members"])

fact_pairs contains ["set-by-the-members", value] if value := told_fact("set-by-the-members")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["set-by-the-members"] if not "set-by-the-members" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the Garden Membership decided on it, for the nature of the problem
met contains "set-by-the-members" if facts["set-by-the-members"] == true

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
#     "set-by-the-members": "It is up to the Garden Membership to decide on a
#       cure period for the member to correct the problem,
#       depending on the nature of the problem."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
