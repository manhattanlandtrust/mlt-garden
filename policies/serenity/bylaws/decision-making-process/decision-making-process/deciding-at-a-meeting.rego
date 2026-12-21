# METADATA
# title: "Deciding at a meeting"
# description: >-
#   The members decide everything about the garden together:
#   its design, its events and its programs.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#deciding-at-a-meeting"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "deciding-at-a-meeting"
#     title: "Deciding at a meeting"
#     comments: "file://./comments.md#deciding-at-a-meeting"
#     kind: "permission"
#     topic: "voting"
#     subject: "A decision about the garden"
#     action: "be made"
#     facts:
#       - id: "members-present"
#         type: "number"
#         label: "the number of members present"
#       - id: "voting-members"
#         type: "number"
#         label: "the number of members"
#       - id: "votes-for"
#         type: "number"
#         label: "the number of votes for it"
#       - id: "votes-against"
#         type: "number"
#         label: "the number of votes against it"
#     requirements:
#       - id: "at-a-meeting"
#         condition:
#           match: "all"
#           tests:
#             - fact: "members-present"
#               compare: "at-least"
#               to:
#                 share: {numerator: 2, denominator: 3, of: "voting-members"}
#         reason: "At a general garden meeting, with a quorum:
#           two thirds of the membership there."
#       - id: "majority"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "more-than"
#               to: {fact: "votes-against"}
#         reason: "By a majority vote of the Garden Membership."
#     standard: "meetings.fairgarden.org/policies/deciding"
package handbook.serenity.policies["deciding-at-a-meeting"]

import rego.v1

# METADATA
# title: "Deciding at a meeting"
# description: >-
#   A decision about the garden may be made only if all of these are true:
#
#   (a) the number of members present is at least two-thirds of the members;
#
#   (b) the number of votes for it is more than the number of votes against it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "voting"
#   facts:
#     - "members-present"
#     - "voting-members"
#     - "votes-for"
#     - "votes-against"
#   standard: "meetings.fairgarden.org/policies/deciding"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# members-present: the number of members present; a number
# voting-members: the number of members; a number
# votes-for: the number of votes for it; a number
# votes-against: the number of votes against it; a number
told_fact("members-present") := input.facts["members-present"] if is_number(input.facts["members-present"])

told_fact("voting-members") := input.facts["voting-members"] if is_number(input.facts["voting-members"])

told_fact("votes-for") := input.facts["votes-for"] if is_number(input.facts["votes-for"])

told_fact("votes-against") := input.facts["votes-against"] if is_number(input.facts["votes-against"])

fact_pairs contains [id, value] if {
	some id in ["members-present", "voting-members", "votes-for", "votes-against"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["members-present", "voting-members", "votes-for", "votes-against"]; not id in told]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of members present is at least two-thirds of the members
met contains "at-a-meeting" if hundredths(facts["members-present"]) * 3 >= 2 * hundredths(facts["voting-members"])

# (b) the number of votes for it is more than the number of votes against it
met contains "majority" if facts["votes-for"] > facts["votes-against"]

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
#     "at-a-meeting": "At a general garden meeting, with a quorum:
#       two thirds of the membership there."
#     majority: "By a majority vote of the Garden Membership."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
