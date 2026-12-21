# METADATA
# title: "Amending the by-laws"
# description: >-
#   The by-laws and Garden Rules change as the garden needs them to,
#   by the members together.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#amending-the-by-laws"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "amending-the-bylaws"
#     title: "Amending the by-laws"
#     comments: "file://./comments.md#amending-the-by-laws"
#     kind: "permission"
#     topic: "amendments"
#     subject: "An amendment of the By-Laws or Garden Rules"
#     action: "pass"
#     facts:
#       - id: "members-taking-part"
#         type: "number"
#         label: "the number of members taking part"
#       - id: "voting-members"
#         type: "number"
#         label: "the number of members"
#       - id: "votes-for"
#         type: "number"
#         label: "the number of votes for it"
#       - id: "votes-cast"
#         type: "number"
#         label: "the number of votes cast"
#     requirements:
#       - id: "at-a-meeting"
#         condition:
#           match: "all"
#           tests:
#             - fact: "members-taking-part"
#               compare: "at-least"
#               to:
#                 share: {numerator: 2, denominator: 3, of: "voting-members"}
#         reason: "At a general garden meeting, with a quorum, as any decision:
#           two thirds of the membership taking part."
#       - id: "majority"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "more-than"
#               to: {share: {numerator: 1, denominator: 2, of: "votes-cast"}}
#         reason: "By a majority vote, as any decision, whenever it is needed."
#     standard: "procedure.fairgarden.org/policies/amending-the-bylaws"
package handbook.serenity.policies["amending-the-bylaws"]

import rego.v1

# METADATA
# title: "Amending the by-laws"
# description: >-
#   An amendment of the By-Laws or Garden Rules may pass only
#   if all of these are true:
#
#   (a) the number of members taking part is at least two-thirds of the members;
#
#   (b) the number of votes for it is more than 50% of the votes cast.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "amendments"
#   facts:
#     - "members-taking-part"
#     - "voting-members"
#     - "votes-for"
#     - "votes-cast"
#   standard: "procedure.fairgarden.org/policies/amending-the-bylaws"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# members-taking-part: the number of members taking part; a number
# voting-members: the number of members; a number
# votes-for: the number of votes for it; a number
# votes-cast: the number of votes cast; a number
told_fact("members-taking-part") := input.facts["members-taking-part"] if is_number(input.facts["members-taking-part"])

told_fact("voting-members") := input.facts["voting-members"] if is_number(input.facts["voting-members"])

told_fact("votes-for") := input.facts["votes-for"] if is_number(input.facts["votes-for"])

told_fact("votes-cast") := input.facts["votes-cast"] if is_number(input.facts["votes-cast"])

fact_pairs contains [id, value] if {
	some id in ["members-taking-part", "voting-members", "votes-for", "votes-cast"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["members-taking-part", "voting-members", "votes-for", "votes-cast"]; not id in told]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of members taking part is at least two-thirds of the members
met contains "at-a-meeting" if hundredths(facts["members-taking-part"]) * 3 >= 2 * hundredths(facts["voting-members"])

# (b) the number of votes for it is more than 50% of the votes cast
met contains "majority" if hundredths(facts["votes-for"]) * 2 > 1 * hundredths(facts["votes-cast"])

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
#     "at-a-meeting": "At a general garden meeting, with a quorum,
#       as any decision: two thirds of the membership taking part."
#     majority: "By a majority vote, as any decision, whenever it is needed."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
