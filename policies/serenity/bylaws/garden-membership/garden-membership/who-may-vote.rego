# METADATA
# title: "Who may vote"
# description: "The members decide, each in person, at a meeting."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-may-vote"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "who-may-vote"
#     title: "Who may vote"
#     comments: "file://./comments.md#who-may-vote"
#     kind: "permission"
#     topic: "voting"
#     subject: "Someone"
#     action: "vote"
#     facts:
#       - id: "voting-member"
#         type: "yes-no"
#         label: "they are a garden member, 18 or older"
#         negative: "they are not a garden member 18 or older"
#       - id: "at-the-meeting"
#         type: "yes-no"
#         label: "they are at the meeting"
#         negative: "they are not at the meeting"
#       - id: "through-representative"
#         type: "yes-no"
#         label: "they vote by proxy or absentee ballot"
#         negative: "they vote themselves"
#     requirements:
#       - id: "member"
#         condition: {match: "all", tests: [{fact: "voting-member", is: true}]}
#         reason: "Only members vote, and only those 18 or older;
#           volunteers do not."
#       - id: "in-person"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "at-the-meeting", is: true}
#             - {fact: "through-representative", is: false}
#         reason: "At a general garden meeting: no absentee or proxy votes."
#     standard: "membership.fairgarden.org/policies/voting"
package handbook.serenity.policies["who-may-vote"]

import rego.v1

# METADATA
# title: "Who may vote"
# description: >-
#   Someone may vote only if all of these are true:
#
#   (a) they are a garden member, 18 or older;
#
#   (b) all of these are true:
#         (i) they are at the meeting;
#         (ii) they vote themselves.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "voting"
#   facts:
#     - "voting-member"
#     - "at-the-meeting"
#     - "through-representative"
#   standard: "membership.fairgarden.org/policies/voting"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# voting-member: whether they are a garden member, 18 or older; true or false
# at-the-meeting: whether they are at the meeting; true or false
# through-representative: whether they vote by proxy or absentee ballot;
# true or false
told_fact("voting-member") := input.facts["voting-member"] if is_boolean(input.facts["voting-member"])

told_fact("at-the-meeting") := input.facts["at-the-meeting"] if is_boolean(input.facts["at-the-meeting"])

told_fact("through-representative") := input.facts["through-representative"] if {
	is_boolean(input.facts["through-representative"])
}

fact_pairs contains [id, value] if {
	some id in ["voting-member", "at-the-meeting", "through-representative"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["voting-member", "at-the-meeting", "through-representative"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they are a garden member, 18 or older
met contains "member" if facts["voting-member"] == true

# (b) all of these are true:
#       (i) they are at the meeting;
#       (ii) they vote themselves
met contains "in-person" if {
	facts["at-the-meeting"] == true
	facts["through-representative"] == false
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
#     member: "Only members vote, and only those 18 or older;
#       volunteers do not."
#     "in-person": "At a general garden meeting: no absentee or proxy votes."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
