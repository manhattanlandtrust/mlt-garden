# METADATA
# title: "Settling a dispute"
# description: >-
#   Disagreements are inevitable, and settled in steps, in good faith.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#settling-a-dispute"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "settling-a-dispute"
#     title: "Settling a dispute"
#     comments: "file://./comments.md#settling-a-dispute"
#     kind: "choice"
#     topic: "grievances"
#     lead: "A dispute between members, or with Garden Leadership, goes next to"
#     facts:
#       - id: "talked-in-good-faith"
#         type: "yes-no"
#         label: "they have talked directly and respectfully"
#         negative: "they have not talked yet"
#       - id: "mediated"
#         type: "yes-no"
#         label: "Garden Leadership has mediated it"
#         negative: "nobody has mediated it"
#     outcomes:
#       - id: "talk"
#         label: "direct, respectful conversation between them"
#       - id: "mediation"
#         label: "Garden Leadership, for mediation"
#       - id: "meeting"
#         label: "the next membership meeting, whose decision they abide by"
#     cases:
#       - id: "first"
#         condition:
#           match: "all"
#           tests: [{fact: "talked-in-good-faith", is: false}]
#         outcome: "talk"
#       - id: "second"
#         condition: {match: "all", tests: [{fact: "mediated", is: false}]}
#         outcome: "mediation"
#     otherwise: "meeting"
#     standard: "procedure.fairgarden.org/policies/disputes"
package handbook.carver.policies["settling-a-dispute"]

import rego.v1

# METADATA
# title: "Settling a dispute"
# description: >-
#   A dispute between members, or with Garden Leadership,
#   goes next to the first of these that applies:
#
#   (a) direct, respectful conversation between them,
#   if they have not talked yet;
#
#   (b) Garden Leadership, for mediation, if nobody has mediated it;
#
#   (c) the next membership meeting, whose decision they abide by,
#   in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "grievances"
#   facts:
#     - "talked-in-good-faith"
#     - "mediated"
#   standard: "procedure.fairgarden.org/policies/disputes"
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# talked-in-good-faith: whether they have talked directly and respectfully;
# true or false
# mediated: whether Garden Leadership has mediated it; true or false
told_fact("talked-in-good-faith") := input.facts["talked-in-good-faith"] if {
	is_boolean(input.facts["talked-in-good-faith"])
}

told_fact("mediated") := input.facts.mediated if is_boolean(input.facts.mediated)

fact_pairs contains [id, value] if {
	some id in ["talked-in-good-faith", "mediated"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["talked-in-good-faith", "mediated"]; not id in told]

# (a) direct, respectful conversation between them, if they have not talked yet
fits contains "first" if facts["talked-in-good-faith"] == false

# (b) Garden Leadership, for mediation, if nobody has mediated it
fits contains "second" if facts.mediated == false

default first_fit := "meeting"

# The first case that fits is the answer, and otherwise the last.
first_fit := "talk" if {
	"first" in fits
} else := "mediation" if {
	"second" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {
	"talk": "direct, respectful conversation between them",
	"mediation": "Garden Leadership, for mediation",
	"meeting": "the next membership meeting, whose decision they abide by",
}
