# METADATA
# title: "Assigning a bed"
# description: >-
#   Every member can grow something, and nobody holds more than their share
#   while others wait.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#assigning-a-bed"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "assigning-a-bed"
#     title: "Assigning a bed"
#     comments: "file://./comments.md#assigning-a-bed"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A garden bed"
#     action: "go to someone"
#     facts:
#       - id: "holds-one-already"
#         type: "yes-no"
#         label: "they occupy a bed already"
#         negative: "they occupy no bed"
#       - id: "sharing-it"
#         type: "yes-no"
#         label: "they are sharing it with the member who has it"
#         negative: "they are not sharing it"
#       - id: "next-in-line"
#         type: "yes-no"
#         label: "nobody is ahead of them on a waiting list"
#         negative: "someone is ahead of them"
#     requirements:
#       - id: "one"
#         condition:
#           match: "all"
#           tests: [{fact: "holds-one-already", is: false}]
#         unless: {match: "all", tests: [{fact: "sharing-it", is: true}]}
#         reason: "Each garden member can occupy one garden bed,
#           though members can share plot space if they like."
#       - id: "in-turn"
#         condition: {match: "all", tests: [{fact: "next-in-line", is: true}]}
#         reason: "When there are no beds, new members wait on a waiting list;
#           volunteers have less priority than members."
#     standard: "operations.fairgarden.org/policies/resource-allocation"
package handbook.serenity.policies["assigning-a-bed"]

import rego.v1

# METADATA
# title: "Assigning a bed"
# description: >-
#   A garden bed may go to someone only if all of these are true:
#
#   (a) they occupy no bed, unless they are sharing it with the member
#   who has it;
#
#   (b) nobody is ahead of them on a waiting list.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "holds-one-already"
#     - "sharing-it"
#     - "next-in-line"
#   standard: "operations.fairgarden.org/policies/resource-allocation"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# holds-one-already: whether they occupy a bed already; true or false
# sharing-it: whether they are sharing it with the member who has it;
# true or false
# next-in-line: whether nobody is ahead of them on a waiting list; true or false
told_fact("holds-one-already") := input.facts["holds-one-already"] if is_boolean(input.facts["holds-one-already"])

told_fact("sharing-it") := input.facts["sharing-it"] if is_boolean(input.facts["sharing-it"])

told_fact("next-in-line") := input.facts["next-in-line"] if is_boolean(input.facts["next-in-line"])

fact_pairs contains [id, value] if {
	some id in ["holds-one-already", "sharing-it", "next-in-line"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["holds-one-already", "sharing-it", "next-in-line"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they occupy no bed, unless they are sharing it with the member who has it
met contains "one" if facts["holds-one-already"] == false

# (b) nobody is ahead of them on a waiting list
met contains "in-turn" if facts["next-in-line"] == true

# When (a) is not asked.
waived contains "one" if facts["sharing-it"] == true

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
#     one: "Each garden member can occupy one garden bed,
#       though members can share plot space if they like."
#     "in-turn": "When there are no beds, new members wait on a waiting list;
#       volunteers have less priority than members."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
