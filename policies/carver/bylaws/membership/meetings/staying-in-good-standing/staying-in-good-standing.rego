# METADATA
# title: "Staying in good standing"
# description: "Members come to meetings, where the garden is decided."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#staying-in-good-standing"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "staying-in-good-standing"
#     title: "Staying in good standing"
#     comments: "file://./comments.md#staying-in-good-standing"
#     kind: "permission"
#     topic: "membership"
#     subject: "A member"
#     action: "stay in good standing"
#     facts:
#       - id: "meetings-attended"
#         type: "number"
#         label: "the meetings they attended"
#       - id: "meetings-missed-in-a-row"
#         type: "number"
#         label: "the meetings in a row they have missed"
#     requirements:
#       - id: "meetings"
#         condition:
#           match: "all"
#           tests:
#             - fact: "meetings-attended"
#               compare: "at-least"
#               to: {number: 3}
#             - fact: "meetings-missed-in-a-row"
#               compare: "less-than"
#               to: {number: 4}
#         reason: "They attend at least three of the meetings,
#           and never miss more than three in a row;
#           anyone who cannot come emails the garden in advance."
#     standard: "membership.fairgarden.org/policies/good-standing"
package handbook.carver.policies["staying-in-good-standing"]

import rego.v1

# METADATA
# title: "Staying in good standing"
# description: >-
#   A member may stay in good standing only if all of these are true:
#     (i) the meetings they attended is at least 3;
#     (ii) the meetings in a row they have missed is less than 4.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "meetings-attended"
#     - "meetings-missed-in-a-row"
#   standard: "membership.fairgarden.org/policies/good-standing"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# meetings-attended: the meetings they attended; a number
# meetings-missed-in-a-row: the meetings in a row they have missed; a number
told_fact("meetings-attended") := input.facts["meetings-attended"] if is_number(input.facts["meetings-attended"])

told_fact("meetings-missed-in-a-row") := input.facts["meetings-missed-in-a-row"] if {
	is_number(input.facts["meetings-missed-in-a-row"])
}

fact_pairs contains [id, value] if {
	some id in ["meetings-attended", "meetings-missed-in-a-row"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["meetings-attended", "meetings-missed-in-a-row"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) the meetings they attended is at least 3;
#       (ii) the meetings in a row they have missed is less than 4
met contains "meetings" if {
	facts["meetings-attended"] >= 3
	facts["meetings-missed-in-a-row"] < 4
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
#     meetings: "They attend at least three of the meetings,
#       and never miss more than three in a row;
#       anyone who cannot come emails the garden in advance."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
