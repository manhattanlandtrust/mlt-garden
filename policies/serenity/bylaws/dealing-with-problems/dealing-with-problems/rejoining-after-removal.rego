# METADATA
# title: "Rejoining after removal"
# description: "Removal need not be forever."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#rejoining-after-removal"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "rejoining-after-removal"
#     title: "Rejoining after removal"
#     comments: "file://./comments.md#rejoining-after-removal"
#     kind: "permission"
#     topic: "membership"
#     subject: "Someone removed from the garden"
#     action: "apply for membership again"
#     facts:
#       - id: "next-season"
#         type: "yes-no"
#         label: "it is the following season, or later"
#         negative: "it is the same season"
#       - id: "problem-allows"
#         type: "yes-no"
#         label: "the problem allows it"
#         negative: "the problem rules it out"
#     requirements:
#       - id: "next-season"
#         condition: {match: "all", tests: [{fact: "next-season", is: true}]}
#         reason: "The following season."
#       - id: "problem-allows"
#         condition: {match: "all", tests: [{fact: "problem-allows", is: true}]}
#         reason: "Depending on the nature of the problem."
#     standard: "membership.fairgarden.org/policies/readmission"
package handbook.serenity.policies["rejoining-after-removal"]

import rego.v1

# METADATA
# title: "Rejoining after removal"
# description: >-
#   Someone removed from the garden may apply for membership again only
#   if all of these are true:
#
#   (a) it is the following season, or later;
#
#   (b) the problem allows it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "next-season"
#     - "problem-allows"
#   standard: "membership.fairgarden.org/policies/readmission"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# next-season: whether it is the following season, or later; true or false
# problem-allows: whether the problem allows it; true or false
told_fact("next-season") := input.facts["next-season"] if is_boolean(input.facts["next-season"])

told_fact("problem-allows") := input.facts["problem-allows"] if is_boolean(input.facts["problem-allows"])

fact_pairs contains [id, value] if {
	some id in ["next-season", "problem-allows"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["next-season", "problem-allows"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is the following season, or later
met contains "next-season" if facts["next-season"] == true

# (b) the problem allows it
met contains "problem-allows" if facts["problem-allows"] == true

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
#     "next-season": "The following season."
#     "problem-allows": "Depending on the nature of the problem."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
