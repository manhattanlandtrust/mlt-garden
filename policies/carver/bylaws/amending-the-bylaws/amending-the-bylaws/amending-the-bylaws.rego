# METADATA
# title: "Amending the bylaws"
# description: >-
#   The bylaws change as the garden community does, with everyone told in time.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#amending-the-bylaws"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "amending-the-bylaws"
#     title: "Amending the bylaws"
#     comments: "file://./comments.md#amending-the-bylaws"
#     kind: "permission"
#     topic: "amendments"
#     subject: "An amendment to these Bylaws and Garden Rules"
#     action: "pass"
#     facts:
#       - id: "proposed-in-writing"
#         type: "yes-no"
#         label: "it was submitted in writing to Garden Leadership"
#         negative: "it was not"
#       - id: "leadership-reviewed"
#         type: "yes-no"
#         label: "Garden Leadership reviewed it"
#         negative: "it has not"
#       - id: "change-notice"
#         type: "number"
#         label: "the notice members had"
#         unit: "days"
#       - id: "votes-for"
#         type: "number"
#         label: "the number of votes for it"
#       - id: "members-taking-part"
#         type: "number"
#         label: "the number of active members in good standing present,
#           or returning a written ballot"
#     requirements:
#       - id: "in-writing"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "proposed-in-writing", is: true}
#             - {fact: "leadership-reviewed", is: true}
#         reason: "It is submitted in writing to Garden Leadership,
#           reviewed by it, and brought to the membership."
#       - id: "notice"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "change-notice", compare: "at-least", to: {number: 14}}
#         reason: "Members are told of it at least fourteen (14) days before
#           the vote."
#       - id: "majority"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "more-than"
#               to:
#                 share:
#                   numerator: 1
#                   denominator: 2
#                   of: "members-taking-part"
#         reason: "By a simple majority, more than 50%,
#           of active members in good standing present at a properly noticed
#           meeting, or by written ballot; it takes effect on announcement,
#           and every member gets a new copy."
#     standard: "procedure.fairgarden.org/policies/amending-the-bylaws"
package handbook.carver.policies["amending-the-bylaws"]

import rego.v1

# METADATA
# title: "Amending the bylaws"
# description: >-
#   An amendment to these Bylaws and Garden Rules may pass only
#   if all of these are true:
#
#   (a) all of these are true:
#         (i) it was submitted in writing to Garden Leadership;
#         (ii) Garden Leadership reviewed it;
#   (b) the notice members had is at least 14 days;
#
#   (c) the number of votes for it is more than 50% of the active members in
#   good standing present, or returning a written ballot.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "amendments"
#   facts:
#     - "proposed-in-writing"
#     - "leadership-reviewed"
#     - "change-notice"
#     - "votes-for"
#     - "members-taking-part"
#   standard: "procedure.fairgarden.org/policies/amending-the-bylaws"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# proposed-in-writing: whether it was submitted in writing to Garden Leadership;
# true or false
# leadership-reviewed: whether Garden Leadership reviewed it; true or false
# change-notice: the notice members had; a number of days
# votes-for: the number of votes for it; a number
# members-taking-part: the number of active members in good standing present,
# or returning a written ballot; a number
told_fact("proposed-in-writing") := input.facts["proposed-in-writing"] if is_boolean(input.facts["proposed-in-writing"])

told_fact("leadership-reviewed") := input.facts["leadership-reviewed"] if is_boolean(input.facts["leadership-reviewed"])

told_fact("change-notice") := input.facts["change-notice"] if is_number(input.facts["change-notice"])

told_fact("votes-for") := input.facts["votes-for"] if is_number(input.facts["votes-for"])

told_fact("members-taking-part") := input.facts["members-taking-part"] if is_number(input.facts["members-taking-part"])

fact_pairs contains [id, value] if {
	some id in ["proposed-in-writing", "leadership-reviewed", "change-notice", "votes-for", "members-taking-part"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["proposed-in-writing", "leadership-reviewed", "change-notice", "votes-for", "members-taking-part"]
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

# (a) all of these are true:
#       (i) it was submitted in writing to Garden Leadership;
#       (ii) Garden Leadership reviewed it
met contains "in-writing" if {
	facts["proposed-in-writing"] == true
	facts["leadership-reviewed"] == true
}

# (b) the notice members had is at least 14 days
met contains "notice" if facts["change-notice"] >= 14

# (c) the number of votes for it is more than 50% of the active members in good
#     standing present, or returning a written ballot
met contains "majority" if hundredths(facts["votes-for"]) * 2 > 1 * hundredths(facts["members-taking-part"])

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
#     "in-writing": "It is submitted in writing to Garden Leadership,
#       reviewed by it, and brought to the membership."
#     notice: "Members are told of it at least fourteen (14) days before
#       the vote."
#     majority: "By a simple majority, more than 50%,
#       of active members in good standing present at a properly noticed
#       meeting, or by written ballot; it takes effect on announcement,
#       and every member gets a new copy."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
