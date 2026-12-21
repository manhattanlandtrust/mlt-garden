# METADATA
# title: "Keeping a plot"
# description: >-
#   Neglected plots invite vermin and pests, so a plot is kept up, or given up.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#keeping-a-plot"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "keeping-a-plot"
#     title: "Keeping a plot"
#     comments: "file://./comments.md#keeping-a-plot"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Whoever has a plot"
#     action: "count on keeping their membership"
#     facts:
#       - id: "kept-up"
#         type: "yes-no"
#         label: "it is tended, and its surroundings neat"
#         negative: "it is overgrown or untended"
#       - id: "notices"
#         type: "number"
#         label: "the written notices they have had"
#       - id: "days-since-notice"
#         type: "number"
#         label: "the time since the second notice"
#         unit: "days"
#     requirements:
#       - id: "kept-up"
#         condition:
#           match: "any"
#           tests:
#             - fact: "kept-up"
#               is: true
#             - fact: "notices"
#               compare: "less-than"
#               to: {number: 2}
#             - fact: "days-since-notice"
#               compare: "less-than"
#               to: {number: 10}
#         reason: "A plot overgrown or untended, or its surroundings untidy,
#           or a structure unapproved: its holder is told in writing twice,
#           and if nothing changes within ten days,
#           their membership may be revoked for the season."
#     standard: "operations.fairgarden.org/policies/resource-keeping"
package handbook.carver.policies["keeping-a-plot"]

import rego.v1

# METADATA
# title: "Keeping a plot"
# description: >-
#   Whoever has a plot may count on keeping their membership only
#   if at least one of these is true:
#     (i) it is tended, and its surroundings neat;
#     (ii) the written notices they have had is less than 2;
#     (iii) the time since the second notice is less than 10 days.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "kept-up"
#     - "notices"
#     - "days-since-notice"
#   standard: "operations.fairgarden.org/policies/resource-keeping"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# kept-up: whether it is tended, and its surroundings neat; true or false
# notices: the written notices they have had; a number
# days-since-notice: the time since the second notice; a number of days
told_fact("kept-up") := input.facts["kept-up"] if is_boolean(input.facts["kept-up"])

told_fact("notices") := input.facts.notices if is_number(input.facts.notices)

told_fact("days-since-notice") := input.facts["days-since-notice"] if is_number(input.facts["days-since-notice"])

fact_pairs contains [id, value] if {
	some id in ["kept-up", "notices", "days-since-notice"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["kept-up", "notices", "days-since-notice"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) it is tended, and its surroundings neat;
#       (ii) the written notices they have had is less than 2;
#       (iii) the time since the second notice is less than 10 days
met contains "kept-up" if facts["kept-up"] == true

met contains "kept-up" if facts.notices < 2

met contains "kept-up" if facts["days-since-notice"] < 10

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
#     "kept-up": "A plot overgrown or untended, or its surroundings untidy,
#       or a structure unapproved: its holder is told in writing twice,
#       and if nothing changes within ten days, their membership may be revoked
#       for the season."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
