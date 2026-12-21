# METADATA
# title: "An emergency suspension"
# description: >-
#   A real risk can be stopped at once, by several officers,
#   and the members review it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#an-emergency-suspension"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "an-emergency-suspension"
#     title: "An emergency suspension"
#     comments: "file://./comments.md#an-emergency-suspension"
#     kind: "permission"
#     topic: "grievances"
#     subject: "The Executive Committee"
#     action: "suspend a member’s access and privileges before
#       membership review"
#     facts:
#       - id: "immediate-risk"
#         type: "yes-no"
#         label: "there is a reasonable basis to believe their access is an
#           immediate risk"
#         negative: "there is no such basis"
#       - id: "executive-approving"
#         type: "number"
#         label: "the members of the Executive Committee approving it"
#       - id: "involved-recused"
#         type: "yes-no"
#         label: "every officer involved recused themselves"
#         negative: "an officer involved took part"
#       - id: "reviewed-at-next-meeting"
#         type: "yes-no"
#         label: "it goes to the next member meeting"
#         negative: "it does not"
#     requirements:
#       - id: "risk"
#         condition: {match: "all", tests: [{fact: "immediate-risk", is: true}]}
#         reason: "Only on a reasonable basis to believe the member’s access
#           risks members, visitors, property, operations, an approved activity,
#           or the garden’s obligations to MLT."
#       - id: "three"
#         condition:
#           match: "all"
#           tests:
#             - fact: "executive-approving"
#               compare: "at-least"
#               to: {number: 3}
#             - fact: "involved-recused"
#               is: true
#         reason: "At least three members of the Executive Committee approve it,
#           any officer involved recusing themselves."
#       - id: "reviewed"
#         condition:
#           match: "all"
#           tests: [{fact: "reviewed-at-next-meeting", is: true}]
#         reason: "The membership reviews it, and votes,
#           at the next member meeting."
#     standard: "membership.fairgarden.org/policies/emergency-suspension"
package handbook.carver.policies["an-emergency-suspension"]

import rego.v1

# METADATA
# title: "An emergency suspension"
# description: >-
#   The Executive Committee may suspend a member’s access
#   and privileges before membership review only if all of these are true:
#
#   (a) there is a reasonable basis to believe their access is an
#   immediate risk;
#
#   (b) all of these are true:
#         (i) the members of the Executive Committee approving it is at least 3;
#         (ii) every officer involved recused themselves;
#   (c) it goes to the next member meeting.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "grievances"
#   facts:
#     - "immediate-risk"
#     - "executive-approving"
#     - "involved-recused"
#     - "reviewed-at-next-meeting"
#   standard: "membership.fairgarden.org/policies/emergency-suspension"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# immediate-risk: whether there is a reasonable basis to believe their access is
# an immediate risk; true or false
# executive-approving: the members of the Executive Committee approving it;
# a number
# involved-recused: whether every officer involved recused themselves;
# true or false
# reviewed-at-next-meeting: whether it goes to the next member meeting;
# true or false
told_fact("immediate-risk") := input.facts["immediate-risk"] if is_boolean(input.facts["immediate-risk"])

told_fact("executive-approving") := input.facts["executive-approving"] if is_number(input.facts["executive-approving"])

told_fact("involved-recused") := input.facts["involved-recused"] if is_boolean(input.facts["involved-recused"])

told_fact("reviewed-at-next-meeting") := input.facts["reviewed-at-next-meeting"] if {
	is_boolean(input.facts["reviewed-at-next-meeting"])
}

fact_pairs contains [id, value] if {
	some id in ["immediate-risk", "executive-approving", "involved-recused", "reviewed-at-next-meeting"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["immediate-risk", "executive-approving", "involved-recused", "reviewed-at-next-meeting"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) there is a reasonable basis to believe their access is an immediate risk
met contains "risk" if facts["immediate-risk"] == true

# (b) all of these are true:
#       (i) the members of the Executive Committee approving it is at least 3;
#       (ii) every officer involved recused themselves
met contains "three" if {
	facts["executive-approving"] >= 3
	facts["involved-recused"] == true
}

# (c) it goes to the next member meeting
met contains "reviewed" if facts["reviewed-at-next-meeting"] == true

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
#     risk: "Only on a reasonable basis to believe the member’s access risks
#       members, visitors, property, operations, an approved activity,
#       or the garden’s obligations to MLT."
#     three: "At least three members of the Executive Committee approve it,
#       any officer involved recusing themselves."
#     reviewed: "The membership reviews it, and votes,
#       at the next member meeting."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"an-emergency-suspension": {
		"says": "Suspend a member’s access and privileges before membership review",
		"outcome": "executive",
		"label": "the Executive Committee",
		"authority": "executive",
	},
}
