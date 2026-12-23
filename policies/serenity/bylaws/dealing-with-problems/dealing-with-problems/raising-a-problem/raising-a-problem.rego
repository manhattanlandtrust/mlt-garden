# METADATA
# title: "Raising a problem"
# description: >-
#   A problem is dealt with in the open, and never behind anyone’s back.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#raising-a-problem"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "raising-a-problem"
#     title: "Raising a problem"
#     comments: "file://./comments.md#raising-a-problem"
#     kind: "permission"
#     topic: "grievances"
#     subject: "A problem in the garden, or with a member"
#     verb: "is"
#     action: "raised as it should be"
#     facts:
#       - id: "brought-up-at-a-meeting"
#         type: "yes-no"
#         label: "it was brought up at a garden meeting"
#         negative: "it was never brought up at a garden meeting"
#       - id: "member-told"
#         type: "yes-no"
#         label: "the President or next presiding officer told the member of it"
#         negative: "the member was not told of it"
#     requirements:
#       - id: "brought-up-at-a-meeting"
#         condition:
#           match: "all"
#           tests: [{fact: "brought-up-at-a-meeting", is: true}]
#         reason: "It is brought up at a garden meeting."
#       - id: "member-told"
#         condition: {match: "all", tests: [{fact: "member-told", is: true}]}
#         reason: "The President or next presiding officer notifies the member
#           about it."
package handbook.serenity.policies["raising-a-problem"]

import rego.v1

# METADATA
# title: "Raising a problem"
# description: >-
#   A problem in the garden, or with a member is raised as it should be only
#   if all of these are true:
#
#   (a) it was brought up at a garden meeting;
#
#   (b) the President or next presiding officer told the member of it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "grievances"
#   facts:
#     - "brought-up-at-a-meeting"
#     - "member-told"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# brought-up-at-a-meeting: whether it was brought up at a garden meeting;
# true or false
# member-told: whether the President or next presiding officer told the member
# of it; true or false
told_fact("brought-up-at-a-meeting") := input.facts["brought-up-at-a-meeting"] if {
	is_boolean(input.facts["brought-up-at-a-meeting"])
}

told_fact("member-told") := input.facts["member-told"] if is_boolean(input.facts["member-told"])

fact_pairs contains [id, value] if {
	some id in ["brought-up-at-a-meeting", "member-told"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["brought-up-at-a-meeting", "member-told"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it was brought up at a garden meeting
met contains "brought-up-at-a-meeting" if facts["brought-up-at-a-meeting"] == true

# (b) the President or next presiding officer told the member of it
met contains "member-told" if facts["member-told"] == true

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
#     "brought-up-at-a-meeting": "It is brought up at a garden meeting."
#     "member-told": "The President or next presiding officer notifies the
#       member about it."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
