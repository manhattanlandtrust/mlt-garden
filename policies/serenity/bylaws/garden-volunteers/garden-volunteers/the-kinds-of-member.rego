# METADATA
# title: "Members and volunteers"
# description: >-
#   Members take on the garden; volunteers help without its duties, or its say.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#members-and-volunteers"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-kinds-of-member"
#     title: "Members and volunteers"
#     comments: "file://./comments.md#members-and-volunteers"
#     kind: "choice"
#     topic: "membership"
#     lead: "Someone in the garden is"
#     facts:
#       - id: "voted-full"
#         type: "yes-no"
#         label: "the members voted to accept them as a member"
#         negative: "they were never voted in as a member"
#       - id: "voted-friend"
#         type: "yes-no"
#         label: "they were accepted as a volunteer"
#         negative: "they were never accepted as a volunteer"
#     outcomes:
#       - {id: "member", label: "a garden member"}
#       - {id: "volunteer", label: "a volunteer"}
#       - {id: "visitor", label: "a visitor"}
#     cases:
#       - id: "member"
#         condition: {match: "all", tests: [{fact: "voted-full", is: true}]}
#         outcome: "member"
#       - id: "volunteer"
#         condition: {match: "all", tests: [{fact: "voted-friend", is: true}]}
#         outcome: "volunteer"
#     otherwise: "visitor"
#     standard: "membership.fairgarden.org/policies/tier"
package handbook.serenity.policies["the-kinds-of-member"]

import rego.v1

# METADATA
# title: "Members and volunteers"
# description: >-
#   Someone in the garden is the first of these that applies:
#
#   (a) a garden member, if the members voted to accept them as a member;
#
#   (b) a volunteer, if they were accepted as a volunteer;
#
#   (c) a visitor, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "membership"
#   facts:
#     - "voted-full"
#     - "voted-friend"
#   standard: "membership.fairgarden.org/policies/tier"
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# voted-full: whether the members voted to accept them as a member;
# true or false
# voted-friend: whether they were accepted as a volunteer; true or false
told_fact("voted-full") := input.facts["voted-full"] if is_boolean(input.facts["voted-full"])

told_fact("voted-friend") := input.facts["voted-friend"] if is_boolean(input.facts["voted-friend"])

fact_pairs contains [id, value] if {
	some id in ["voted-full", "voted-friend"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["voted-full", "voted-friend"]; not id in told]

# (a) a garden member, if the members voted to accept them as a member
fits contains "member" if facts["voted-full"] == true

# (b) a volunteer, if they were accepted as a volunteer
fits contains "volunteer" if facts["voted-friend"] == true

default first_fit := "visitor"

# The first case that fits is the answer, and otherwise the last.
first_fit := "member" if {
	"member" in fits
} else := "volunteer" if {
	"volunteer" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {"member": "a garden member", "volunteer": "a volunteer", "visitor": "a visitor"}
