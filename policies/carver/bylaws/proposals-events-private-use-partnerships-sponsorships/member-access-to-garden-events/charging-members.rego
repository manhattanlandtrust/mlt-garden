# METADATA
# title: "Charging members"
# description: "The garden’s events are its members’, whatever they can pay."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#charging-members"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "charging-members"
#     title: "Charging members"
#     comments: "file://./comments.md#charging-members"
#     kind: "permission"
#     topic: "events"
#     subject: "A fee for members at a garden event"
#     action: "be charged"
#     facts:
#       - id: "covers-direct-costs"
#         type: "yes-no"
#         label: "it covers only direct costs, and is disclosed"
#         negative: "it is more than that, or undisclosed"
#       - id: "executive-approved"
#         type: "yes-no"
#         label: "the Executive Committee approved it"
#         negative: "it has not"
#       - id: "nominal"
#         type: "yes-no"
#         label: "it is nominal"
#         negative: "it is not"
#       - id: "excludes-for-inability"
#         type: "yes-no"
#         label: "a member who cannot pay is turned away"
#         negative: "nobody is turned away"
#     requirements:
#       - id: "costs"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "covers-direct-costs", is: true}
#             - {fact: "executive-approved", is: true}
#         reason: "Only to cover direct costs, as materials or supplies,
#           disclosed in the proposal and approved by the Executive Committee;
#           official events and programs are free to members whenever
#           reasonably possible."
#       - id: "nominal"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "nominal", is: true}
#             - {fact: "excludes-for-inability", is: false}
#         reason: "It is nominal, and no member is excluded only for being
#           unable to pay."
#     standard: "events.fairgarden.org/policies/member-fees"
package handbook.carver.policies["charging-members"]

import rego.v1

# METADATA
# title: "Charging members"
# description: >-
#   A fee for members at a garden event may be charged only
#   if all of these are true:
#
#   (a) all of these are true:
#         (i) it covers only direct costs, and is disclosed;
#         (ii) the Executive Committee approved it;
#   (b) all of these are true:
#         (i) it is nominal;
#         (ii) nobody is turned away.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "events"
#   facts:
#     - "covers-direct-costs"
#     - "executive-approved"
#     - "nominal"
#     - "excludes-for-inability"
#   standard: "events.fairgarden.org/policies/member-fees"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# covers-direct-costs: whether it covers only direct costs, and is disclosed;
# true or false
# executive-approved: whether the Executive Committee approved it; true or false
# nominal: whether it is nominal; true or false
# excludes-for-inability: whether a member who cannot pay is turned away;
# true or false
told_fact("covers-direct-costs") := input.facts["covers-direct-costs"] if is_boolean(input.facts["covers-direct-costs"])

told_fact("executive-approved") := input.facts["executive-approved"] if is_boolean(input.facts["executive-approved"])

told_fact("nominal") := input.facts.nominal if is_boolean(input.facts.nominal)

told_fact("excludes-for-inability") := input.facts["excludes-for-inability"] if {
	is_boolean(input.facts["excludes-for-inability"])
}

fact_pairs contains [id, value] if {
	some id in ["covers-direct-costs", "executive-approved", "nominal", "excludes-for-inability"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["covers-direct-costs", "executive-approved", "nominal", "excludes-for-inability"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) it covers only direct costs, and is disclosed;
#       (ii) the Executive Committee approved it
met contains "costs" if {
	facts["covers-direct-costs"] == true
	facts["executive-approved"] == true
}

# (b) all of these are true:
#       (i) it is nominal;
#       (ii) nobody is turned away
met contains "nominal" if {
	facts.nominal == true
	facts["excludes-for-inability"] == false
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
#     costs: "Only to cover direct costs, as materials or supplies,
#       disclosed in the proposal and approved by the Executive Committee;
#       official events and programs are free to members whenever
#       reasonably possible."
#     nominal: "It is nominal, and no member is excluded only for being unable
#       to pay."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
