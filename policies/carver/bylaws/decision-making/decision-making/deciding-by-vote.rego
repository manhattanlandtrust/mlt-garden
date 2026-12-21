# METADATA
# title: "Deciding by vote"
# description: "The members decide what affects them all, by a simple majority."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#deciding-by-vote"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "deciding-by-vote"
#     title: "Deciding by vote"
#     comments: "file://./comments.md#deciding-by-vote"
#     kind: "permission"
#     topic: "voting"
#     subject: "A formal decision put to the members"
#     action: "pass"
#     facts:
#       - id: "votes-for"
#         type: "number"
#         label: "the number of votes for it"
#       - id: "votes-against"
#         type: "number"
#         label: "the number of votes against it"
#     requirements:
#       - id: "majority"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "more-than"
#               to: {fact: "votes-against"}
#         reason: "By a simple majority, more than 50%, of votes cast:
#           in person at a noticed meeting, or by written or electronic ballot,
#           as Garden Leadership decides; results are told to all
#           members promptly."
#     standard: "meetings.fairgarden.org/policies/deciding"
package handbook.carver.policies["deciding-by-vote"]

import rego.v1

# METADATA
# title: "Deciding by vote"
# description: >-
#   A formal decision put to the members may pass only
#   if the number of votes for it is more than the number of votes against it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "voting"
#   facts:
#     - "votes-for"
#     - "votes-against"
#   standard: "meetings.fairgarden.org/policies/deciding"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# votes-for: the number of votes for it; a number
# votes-against: the number of votes against it; a number
told_fact("votes-for") := input.facts["votes-for"] if is_number(input.facts["votes-for"])

told_fact("votes-against") := input.facts["votes-against"] if is_number(input.facts["votes-against"])

fact_pairs contains [id, value] if {
	some id in ["votes-for", "votes-against"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["votes-for", "votes-against"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of votes for it is more than the number of votes against it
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
#     majority: "By a simple majority, more than 50%, of votes cast:
#       in person at a noticed meeting, or by written or electronic ballot,
#       as Garden Leadership decides; results are told to all members promptly."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
