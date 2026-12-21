# METADATA
# title: "Assigning a plot"
# description: "Every member can grow, and plots go fairly, in turn."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#assigning-a-plot"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "assigning-a-plot"
#     title: "Assigning a plot"
#     comments: "file://./comments.md#assigning-a-plot"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A plot"
#     action: "go to a member"
#     facts:
#       - id: "eligible-for-it"
#         type: "yes-no"
#         label: "they are a member"
#         negative: "they are not a member"
#       - id: "next-in-line"
#         type: "yes-no"
#         label: "they are next in turn"
#         negative: "someone is ahead of them"
#       - id: "household-holds"
#         type: "number"
#         label: "the plots their household holds already"
#       - id: "holds-one-already"
#         type: "yes-no"
#         label: "they hold a plot already"
#         negative: "they hold none yet"
#       - id: "second-requests-open"
#         type: "yes-no"
#         label: "it is May 15th or later"
#         negative: "it is before May 15th"
#     requirements:
#       - id: "in-turn"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "eligible-for-it", is: true}
#             - {fact: "next-in-line", is: true}
#         reason: "Plots are assigned first come, first served,
#           and are not transferable; a waitlist is kept
#           when every plot is taken."
#       - id: "household"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "household-holds", compare: "less-than", to: {number: 2}}
#         reason: "No more than two plots go to a single family or household."
#       - id: "second"
#         condition:
#           match: "all"
#           tests: [{fact: "second-requests-open", is: true}]
#         unless:
#           match: "all"
#           tests: [{fact: "holds-one-already", is: false}]
#         reason: "A second plot can be requested from May 15th,
#           and is not guaranteed."
#     standard: "operations.fairgarden.org/policies/resource-allocation"
package handbook.carver.policies["assigning-a-plot"]

import rego.v1

# METADATA
# title: "Assigning a plot"
# description: >-
#   A plot may go to a member only if all of these are true:
#
#   (a) all of these are true:
#         (i) they are a member;
#         (ii) they are next in turn;
#   (b) the plots their household holds already is less than 2;
#
#   (c) it is May 15th or later, unless they hold none yet.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "eligible-for-it"
#     - "next-in-line"
#     - "household-holds"
#     - "holds-one-already"
#     - "second-requests-open"
#   standard: "operations.fairgarden.org/policies/resource-allocation"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# eligible-for-it: whether they are a member; true or false
# next-in-line: whether they are next in turn; true or false
# household-holds: the plots their household holds already; a number
# holds-one-already: whether they hold a plot already; true or false
# second-requests-open: whether it is May 15th or later; true or false
told_fact("eligible-for-it") := input.facts["eligible-for-it"] if is_boolean(input.facts["eligible-for-it"])

told_fact("next-in-line") := input.facts["next-in-line"] if is_boolean(input.facts["next-in-line"])

told_fact("household-holds") := input.facts["household-holds"] if is_number(input.facts["household-holds"])

told_fact("holds-one-already") := input.facts["holds-one-already"] if is_boolean(input.facts["holds-one-already"])

told_fact("second-requests-open") := input.facts["second-requests-open"] if {
	is_boolean(input.facts["second-requests-open"])
}

fact_pairs contains [id, value] if {
	some id in ["eligible-for-it", "next-in-line", "household-holds", "holds-one-already", "second-requests-open"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["eligible-for-it", "next-in-line", "household-holds", "holds-one-already", "second-requests-open"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) they are a member;
#       (ii) they are next in turn
met contains "in-turn" if {
	facts["eligible-for-it"] == true
	facts["next-in-line"] == true
}

# (b) the plots their household holds already is less than 2
met contains "household" if facts["household-holds"] < 2

# (c) it is May 15th or later, unless they hold none yet
met contains "second" if facts["second-requests-open"] == true

# When (c) is not asked.
waived contains "second" if facts["holds-one-already"] == false

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
	not id in waived
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     "in-turn": "Plots are assigned first come, first served,
#       and are not transferable; a waitlist is kept when every plot is taken."
#     household: "No more than two plots go to a single family or household."
#     second: "A second plot can be requested from May 15th,
#       and is not guaranteed."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
