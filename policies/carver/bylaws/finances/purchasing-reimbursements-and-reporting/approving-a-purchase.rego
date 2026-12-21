# METADATA
# title: "Approving a purchase"
# description: >-
#   Small, routine costs are paid without fuss; larger ones are agreed first.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#approving-a-purchase"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "approving-a-purchase"
#     title: "Approving a purchase"
#     comments: "file://./comments.md#approving-a-purchase"
#     kind: "choice"
#     topic: "money"
#     lead: "A purchase with garden funds is approved by"
#     facts:
#       - id: "routine"
#         type: "yes-no"
#         label: "it is a routine, recurring operating expense"
#         negative: "it is not"
#       - id: "emergency"
#         type: "yes-no"
#         label: "it is an emergency, to protect people, property or plants"
#         negative: "it is not"
#       - id: "expense-cost"
#         type: "money"
#         label: "its cost"
#     outcomes:
#       - id: "treasurer"
#         label: "the Treasurer"
#         authority: "position:treasurer"
#       - id: "leadership"
#         label: "Garden Leadership, reported at the next meeting"
#         authority: "executive"
#       - id: "members"
#         label: "a majority vote of the membership, in advance"
#         authority: "membership"
#       - id: "officers"
#         label: "Garden Leadership"
#         authority: "executive"
#     cases:
#       - id: "routine"
#         condition: {match: "all", tests: [{fact: "routine", is: true}]}
#         outcome: "treasurer"
#       - id: "emergency"
#         condition: {match: "all", tests: [{fact: "emergency", is: true}]}
#         outcome: "leadership"
#       - id: "large"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "expense-cost", compare: "more-than", to: {number: 60}}
#         outcome: "members"
#     otherwise: "officers"
#     standard: "finances.fairgarden.org/policies/spending-approval"
package handbook.carver.policies["approving-a-purchase"]

import rego.v1

# METADATA
# title: "Approving a purchase"
# description: >-
#   A purchase with garden funds is approved by the first of these that applies:
#
#   (a) the Treasurer, if it is a routine, recurring operating expense;
#
#   (b) Garden Leadership, reported at the next meeting, if it is an emergency,
#   to protect people, property or plants;
#
#   (c) a majority vote of the membership, in advance,
#   if its cost is more than $60;
#
#   (d) Garden Leadership, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "money"
#   facts:
#     - "routine"
#     - "emergency"
#     - "expense-cost"
#   standard: "finances.fairgarden.org/policies/spending-approval"
decision := {"outcome": outcome, "label": label, "missing": missing, "authority": authority}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# routine: whether it is a routine, recurring operating expense; true or false
# emergency: whether it is an emergency, to protect people, property or plants;
# true or false
# expense-cost: its cost; an amount
told_fact("routine") := input.facts.routine if is_boolean(input.facts.routine)

told_fact("emergency") := input.facts.emergency if is_boolean(input.facts.emergency)

told_fact("expense-cost") := input.facts["expense-cost"] if is_number(input.facts["expense-cost"])

fact_pairs contains [id, value] if {
	some id in ["routine", "emergency", "expense-cost"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["routine", "emergency", "expense-cost"]; not id in told]

# (a) the Treasurer, if it is a routine, recurring operating expense
fits contains "routine" if facts.routine == true

# (b) Garden Leadership, reported at the next meeting, if it is an emergency,
#     to protect people, property or plants
fits contains "emergency" if facts.emergency == true

# (c) a majority vote of the membership, in advance,
#     if its cost is more than $60
fits contains "large" if facts["expense-cost"] > 60

default first_fit := "officers"

# The first case that fits is the answer, and otherwise the last.
first_fit := "treasurer" if {
	"routine" in fits
} else := "leadership" if {
	"emergency" in fits
} else := "members" if {
	"large" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {
	"treasurer": "the Treasurer",
	"leadership": "Garden Leadership, reported at the next meeting",
	"members": "a majority vote of the membership, in advance",
	"officers": "Garden Leadership",
}

default authority := null

authority := authorities[outcome]

# The role that has the authority, for each that is one:
# the name it is assigned by. Or the policy that says.
authorities := {
	"treasurer": "position:treasurer",
	"leadership": "executive",
	"members": "membership",
	"officers": "executive",
}

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"approving-a-purchase": {
		"says": "Approving a purchase",
		"outcome": "approving-a-purchase",
		"label": "whoever “Approving a purchase” says",
		"authority": "policy:approving-a-purchase",
	},
}
