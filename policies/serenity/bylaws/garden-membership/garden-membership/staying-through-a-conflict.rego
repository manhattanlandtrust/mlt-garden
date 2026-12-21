# METADATA
# title: "Staying through a conflict"
# description: >-
#   A conflict at a meeting is settled, or set for the next one,
#   before anyone walks out on it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#staying-through-a-conflict"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "staying-through-a-conflict"
#     title: "Staying through a conflict"
#     comments: "file://./comments.md#staying-through-a-conflict"
#     kind: "permission"
#     topic: "meetings"
#     subject: "A member in a conflict at a meeting"
#     action: "leave the meeting"
#     facts:
#       - id: "conflict-resolved"
#         type: "yes-no"
#         label: "the conflict is resolved"
#         negative: "the conflict is not resolved"
#       - id: "on-the-next-agenda"
#         type: "yes-no"
#         label: "it is on the next agenda"
#         negative: "it is not on the next agenda"
#     requirements:
#       - id: "settled"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "conflict-resolved", is: true}
#             - {fact: "on-the-next-agenda", is: true}
#         reason: "Not until the conflict is resolved,
#           or placed on the next agenda for immediate discussion
#           and resolution."
#     standard: "meetings.fairgarden.org/policies/conflicts-at-a-meeting"
package handbook.serenity.policies["staying-through-a-conflict"]

import rego.v1

# METADATA
# title: "Staying through a conflict"
# description: >-
#   A member in a conflict at a meeting may leave the meeting only
#   if at least one of these is true:
#     (i) the conflict is resolved;
#     (ii) it is on the next agenda.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "conflict-resolved"
#     - "on-the-next-agenda"
#   standard: "meetings.fairgarden.org/policies/conflicts-at-a-meeting"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# conflict-resolved: whether the conflict is resolved; true or false
# on-the-next-agenda: whether it is on the next agenda; true or false
told_fact("conflict-resolved") := input.facts["conflict-resolved"] if is_boolean(input.facts["conflict-resolved"])

told_fact("on-the-next-agenda") := input.facts["on-the-next-agenda"] if is_boolean(input.facts["on-the-next-agenda"])

fact_pairs contains [id, value] if {
	some id in ["conflict-resolved", "on-the-next-agenda"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["conflict-resolved", "on-the-next-agenda"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) the conflict is resolved;
#       (ii) it is on the next agenda
met contains "settled" if facts["conflict-resolved"] == true

met contains "settled" if facts["on-the-next-agenda"] == true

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
#     settled: "Not until the conflict is resolved,
#       or placed on the next agenda for immediate discussion and resolution."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
