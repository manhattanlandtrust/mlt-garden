# METADATA
# title: "Suspending or removing a member"
# description: >-
#   The members, together, decide what happens when a problem goes on,
#   and the member is told why, in writing.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#suspending-or-removing-a-member"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "suspending-or-removing-a-member"
#     title: "Suspending or removing a member"
#     comments: "file://./comments.md#suspending-or-removing-a-member"
#     kind: "permission"
#     topic: "grievances"
#     subject: "The General Membership"
#     action: "suspend or remove a garden member"
#     facts:
#       - id: "cure-period-over"
#         type: "yes-no"
#         label: "the problem continued after the cure period"
#         negative: "the cure period is not over"
#       - id: "members-present"
#         type: "number"
#         label: "the number of members present"
#       - id: "voting-members"
#         type: "number"
#         label: "the number of members"
#       - id: "votes-for"
#         type: "number"
#         label: "the number of votes for it"
#       - id: "votes-cast"
#         type: "number"
#         label: "the number of votes cast"
#       - id: "told-in-writing"
#         type: "yes-no"
#         label: "a letter that the Executive Committee signed tells the
#           member why"
#         negative: "no letter that the Executive Committee signed tells the
#           member why"
#     requirements:
#       - id: "after-the-cure"
#         condition:
#           match: "all"
#           tests: [{fact: "cure-period-over", is: true}]
#         reason: "Only when the problem continues after the cure period."
#       - id: "quorum"
#         condition:
#           match: "all"
#           tests:
#             - fact: "members-present"
#               compare: "at-least"
#               to:
#                 share: {numerator: 2, denominator: 3, of: "voting-members"}
#         reason: "A quorum of 2/3 of the membership has to be present for a
#           vote to take place."
#       - id: "majority"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "more-than"
#               to: {share: {numerator: 1, denominator: 2, of: "votes-cast"}}
#         reason: "By a vote of the General Membership,
#           at a meeting the President or next presiding officer calls."
#       - id: "told"
#         condition:
#           match: "all"
#           tests: [{fact: "told-in-writing", is: true}]
#         reason: "The member is notified in writing of the reason,
#           in a letter the Executive Committee signs."
#     standard: "membership.fairgarden.org/policies/expulsion"
package handbook.serenity.policies["suspending-or-removing-a-member"]

import rego.v1

# METADATA
# title: "Suspending or removing a member"
# description: >-
#   The General Membership may suspend or remove a garden member only
#   if all of these are true:
#
#   (a) the problem continued after the cure period;
#
#   (b) the number of members present is at least two-thirds of the members;
#
#   (c) the number of votes for it is more than 50% of the votes cast;
#
#   (d) a letter that the Executive Committee signed tells the member why.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "grievances"
#   facts:
#     - "cure-period-over"
#     - "members-present"
#     - "voting-members"
#     - "votes-for"
#     - "votes-cast"
#     - "told-in-writing"
#   standard: "membership.fairgarden.org/policies/expulsion"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# cure-period-over: whether the problem continued after the cure period;
# true or false
# members-present: the number of members present; a number
# voting-members: the number of members; a number
# votes-for: the number of votes for it; a number
# votes-cast: the number of votes cast; a number
# told-in-writing: whether a letter that the Executive Committee signed tells
# the member why; true or false
told_fact("cure-period-over") := input.facts["cure-period-over"] if is_boolean(input.facts["cure-period-over"])

told_fact("members-present") := input.facts["members-present"] if is_number(input.facts["members-present"])

told_fact("voting-members") := input.facts["voting-members"] if is_number(input.facts["voting-members"])

told_fact("votes-for") := input.facts["votes-for"] if is_number(input.facts["votes-for"])

told_fact("votes-cast") := input.facts["votes-cast"] if is_number(input.facts["votes-cast"])

told_fact("told-in-writing") := input.facts["told-in-writing"] if is_boolean(input.facts["told-in-writing"])

fact_pairs contains [id, value] if {
	some id in ["cure-period-over", "members-present", "voting-members", "votes-for", "votes-cast", "told-in-writing"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["cure-period-over", "members-present", "voting-members", "votes-for", "votes-cast", "told-in-writing"]
	not id in told
]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the problem continued after the cure period
met contains "after-the-cure" if facts["cure-period-over"] == true

# (b) the number of members present is at least two-thirds of the members
met contains "quorum" if hundredths(facts["members-present"]) * 3 >= 2 * hundredths(facts["voting-members"])

# (c) the number of votes for it is more than 50% of the votes cast
met contains "majority" if hundredths(facts["votes-for"]) * 2 > 1 * hundredths(facts["votes-cast"])

# (d) a letter that the Executive Committee signed tells the member why
met contains "told" if facts["told-in-writing"] == true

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
#     "after-the-cure": "Only when the problem continues after the cure period."
#     quorum: "A quorum of 2/3 of the membership has to be present for a vote to
#       take place."
#     majority: "By a vote of the General Membership,
#       at a meeting the President or next presiding officer calls."
#     told: "The member is notified in writing of the reason,
#       in a letter the Executive Committee signs."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
