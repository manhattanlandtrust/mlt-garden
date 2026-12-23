# METADATA
# title: "Around a plot"
# description: "The paths are safe for everyone, and nothing draws pests."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#around-a-plot"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "around-a-plot"
#     title: "Around a plot"
#     comments: "file://./comments.md#around-a-plot"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A gardener"
#     verb: "is"
#     action: "keeping up the area around their plot"
#     facts:
#       - id: "kept-neat"
#         type: "yes-no"
#         label: "the area around their plot is neat and free of hazards,
#           as containers, pots, weeds, tools or other equipment"
#         negative: "something is left lying around it"
#       - id: "paths-clear"
#         type: "yes-no"
#         label: "the surrounding areas and pathways are free of debris
#           and excessive weeds"
#         negative: "they are overgrown, or littered"
#       - id: "plants-composted"
#         type: "yes-no"
#         label: "its plant material goes to the designated compost areas"
#         negative: "its plant material is left elsewhere"
#     requirements:
#       - id: "kept-neat"
#         condition: {match: "all", tests: [{fact: "kept-neat", is: true}]}
#         reason: "Each gardener keeps the area around their plot neat
#           and free of hazards; the same two-written-notice,
#           ten-day process applies."
#       - id: "paths-clear"
#         condition: {match: "all", tests: [{fact: "paths-clear", is: true}]}
#         reason: "Members keep the surrounding areas
#           and pathways free of debris and excessive weeds."
#       - id: "plants-composted"
#         condition:
#           match: "all"
#           tests: [{fact: "plants-composted", is: true}]
#         reason: "Plant material goes to the designated compost areas."
package handbook.carver.policies["around-a-plot"]

import rego.v1

# METADATA
# title: "Around a plot"
# description: >-
#   A gardener is keeping up the area around their plot only
#   if all of these are true:
#
#   (a) the area around their plot is neat and free of hazards, as containers,
#   pots, weeds, tools or other equipment;
#
#   (b) the surrounding areas and pathways are free of debris
#   and excessive weeds;
#
#   (c) its plant material goes to the designated compost areas.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "kept-neat"
#     - "paths-clear"
#     - "plants-composted"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# kept-neat: whether the area around their plot is neat and free of hazards,
# as containers, pots, weeds, tools or other equipment; true or false
# paths-clear: whether the surrounding areas and pathways are free of debris
# and excessive weeds; true or false
# plants-composted: whether its plant material goes to the designated compost
# areas; true or false
told_fact("kept-neat") := input.facts["kept-neat"] if is_boolean(input.facts["kept-neat"])

told_fact("paths-clear") := input.facts["paths-clear"] if is_boolean(input.facts["paths-clear"])

told_fact("plants-composted") := input.facts["plants-composted"] if is_boolean(input.facts["plants-composted"])

fact_pairs contains [id, value] if {
	some id in ["kept-neat", "paths-clear", "plants-composted"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["kept-neat", "paths-clear", "plants-composted"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the area around their plot is neat and free of hazards, as containers,
#     pots, weeds, tools or other equipment
met contains "kept-neat" if facts["kept-neat"] == true

# (b) the surrounding areas and pathways are free of debris and excessive weeds
met contains "paths-clear" if facts["paths-clear"] == true

# (c) its plant material goes to the designated compost areas
met contains "plants-composted" if facts["plants-composted"] == true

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
#     "kept-neat": "Each gardener keeps the area around their plot neat
#       and free of hazards; the same two-written-notice,
#       ten-day process applies."
#     "paths-clear": "Members keep the surrounding areas
#       and pathways free of debris and excessive weeds."
#     "plants-composted": "Plant material goes to the designated compost areas."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
