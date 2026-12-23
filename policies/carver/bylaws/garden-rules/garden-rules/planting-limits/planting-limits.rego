# METADATA
# title: "Planting limits"
# description: >-
#   Nothing planted crowds or shades the beds around it,
#   and the shared beds stay as agreed.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#planting-limits"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "planting-limits"
#     title: "Planting limits"
#     comments: "file://./comments.md#planting-limits"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Something planted"
#     verb: "is"
#     action: "allowed"
#     facts:
#       - id: "invasive"
#         type: "yes-no"
#         label: "it is invasive, as mint, a shrub or a tree"
#         negative: "it stays where it is planted"
#       - id: "in-raised-bed"
#         type: "yes-no"
#         label: "it is in a raised bed"
#         negative: "it is somewhere else"
#       - id: "plant-kind"
#         type: "choice"
#         label: "what it is, and where"
#         choices:
#           - id: "sunflowers-in-individual-plots"
#             label: "sunflowers in individual plots"
#           - id: "something-else"
#             label: "anything else"
#       - id: "plant-height"
#         type: "number"
#         label: "how tall it grows"
#         unit: "feet"
#       - id: "annual"
#         type: "yes-no"
#         label: "it is an annual flower or vegetable"
#         negative: "it is a perennial, a shrub or a tree"
#       - id: "changes-shared-beds"
#         type: "yes-no"
#         label: "it changes a shared bed without approval"
#         negative: "it does not"
#     requirements:
#       - id: "raised-beds"
#         condition: {match: "all", tests: [{fact: "invasive", is: false}]}
#         unless: {match: "all", tests: [{fact: "in-raised-bed", is: false}]}
#         reason: "No invasive plants, as mint, shrubs or trees,
#           in raised beds."
#       - id: "height-sunflowers-in-individual-plots"
#         condition:
#           match: "all"
#           tests: [{fact: "plant-height", compare: "at-most", to: {number: 5}}]
#         unless:
#           match: "all"
#           tests:
#             - fact: "plant-kind"
#               among: ["sunflowers-in-individual-plots"]
#               not: true
#         reason: "No sunflowers over 5 feet in individual plots."
#       - id: "annuals"
#         condition: {match: "all", tests: [{fact: "annual", is: true}]}
#         reason: "Plant only annual flowers or vegetables."
#       - id: "shared-beds"
#         condition:
#           match: "all"
#           tests: [{fact: "changes-shared-beds", is: false}]
#         reason: "Nobody adds to or removes plantings from a shared bed,
#           or moves anything outside their plot, without prior approval;
#           failure may lead to revocation for the season."
#     standard: "operations.fairgarden.org/policies/planting-limits"
package handbook.carver.policies["planting-limits"]

import rego.v1

# METADATA
# title: "Planting limits"
# description: >-
#   Something planted is allowed only if all of these are true:
#
#   (a) it stays where it is planted, unless it is somewhere else;
#
#   (b) how tall it grows is at most 5 feet, unless what it is,
#   and where is not sunflowers in individual plots;
#
#   (c) it is an annual flower or vegetable;
#
#   (d) it does not.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "invasive"
#     - "in-raised-bed"
#     - "plant-kind"
#     - "plant-height"
#     - "annual"
#     - "changes-shared-beds"
#   standard: "operations.fairgarden.org/policies/planting-limits"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# invasive: whether it is invasive, as mint, a shrub or a tree; true or false
# in-raised-bed: whether it is in a raised bed; true or false
# plant-kind: what it is, and where; one of
# sunflowers-in-individual-plots, something-else
# plant-height: how tall it grows; a number of feet
# annual: whether it is an annual flower or vegetable; true or false
# changes-shared-beds: whether it changes a shared bed without approval;
# true or false
told_fact("invasive") := input.facts.invasive if is_boolean(input.facts.invasive)

told_fact("in-raised-bed") := input.facts["in-raised-bed"] if is_boolean(input.facts["in-raised-bed"])

told_fact("plant-kind") := input.facts["plant-kind"] if {
	is_string(input.facts["plant-kind"])
	input.facts["plant-kind"] in {"sunflowers-in-individual-plots", "something-else"}
}

told_fact("plant-height") := input.facts["plant-height"] if is_number(input.facts["plant-height"])

told_fact("annual") := input.facts.annual if is_boolean(input.facts.annual)

told_fact("changes-shared-beds") := input.facts["changes-shared-beds"] if is_boolean(input.facts["changes-shared-beds"])

fact_pairs contains [id, value] if {
	some id in ["invasive", "in-raised-bed", "plant-kind", "plant-height", "annual", "changes-shared-beds"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["invasive", "in-raised-bed", "plant-kind", "plant-height", "annual", "changes-shared-beds"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it stays where it is planted, unless it is somewhere else
met contains "raised-beds" if facts.invasive == false

# (b) how tall it grows is at most 5 feet, unless what it is,
#     and where is not sunflowers in individual plots
met contains "height-sunflowers-in-individual-plots" if facts["plant-height"] <= 5

# (c) it is an annual flower or vegetable
met contains "annuals" if facts.annual == true

# (d) it does not
met contains "shared-beds" if facts["changes-shared-beds"] == false

# When (a) is not asked.
waived contains "raised-beds" if facts["in-raised-bed"] == false

# When (b) is not asked.
waived contains "height-sunflowers-in-individual-plots" if facts["plant-kind"] != "sunflowers-in-individual-plots"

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
#     "raised-beds": "No invasive plants, as mint, shrubs or trees,
#       in raised beds."
#     "height-sunflowers-in-individual-plots": "No sunflowers over 5 feet in
#       individual plots."
#     annuals: "Plant only annual flowers or vegetables."
#     "shared-beds": "Nobody adds to or removes plantings from a shared bed,
#       or moves anything outside their plot, without prior approval;
#       failure may lead to revocation for the season."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
