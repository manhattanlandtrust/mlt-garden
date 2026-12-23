# METADATA
# title: "Turning the water off"
# description: "No water is wasted, and no mosquitoes nest in it."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#turning-the-water-off"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "turning-the-water-off"
#     title: "Turning the water off"
#     comments: "file://./comments.md#turning-the-water-off"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Whoever used the water"
#     action: "leave the garden"
#     facts:
#       - id: "water-off"
#         type: "yes-no"
#         label: "the water is off, and they checked it again"
#         negative: "the water is on, or nobody checked"
#       - id: "hose-wound"
#         type: "yes-no"
#         label: "the hose is wound"
#         negative: "the hose is left out"
#       - id: "cans-upside-down"
#         type: "yes-no"
#         label: "the watering cans are upside down on the rack"
#         negative: "a watering can holds water"
#     requirements:
#       - id: "water-off"
#         condition: {match: "all", tests: [{fact: "water-off", is: true}]}
#         reason: "The water is off when not in use:
#           double- and triple-check it before leaving."
#       - id: "hose-wound"
#         condition: {match: "all", tests: [{fact: "hose-wound", is: true}]}
#         reason: "The hose is kept wound when not in use."
#       - id: "cans-upside-down"
#         condition:
#           match: "all"
#           tests: [{fact: "cans-upside-down", is: true}]
#         reason: "Watering cans go upside down on the rack,
#           to prevent standing water where mosquitoes nest."
package handbook.carver.policies["turning-the-water-off"]

import rego.v1

# METADATA
# title: "Turning the water off"
# description: >-
#   Whoever used the water may leave the garden only if all of these are true:
#
#   (a) the water is off, and they checked it again;
#
#   (b) the hose is wound;
#
#   (c) the watering cans are upside down on the rack.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "water-off"
#     - "hose-wound"
#     - "cans-upside-down"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# water-off: whether the water is off, and they checked it again; true or false
# hose-wound: whether the hose is wound; true or false
# cans-upside-down: whether the watering cans are upside down on the rack;
# true or false
told_fact("water-off") := input.facts["water-off"] if is_boolean(input.facts["water-off"])

told_fact("hose-wound") := input.facts["hose-wound"] if is_boolean(input.facts["hose-wound"])

told_fact("cans-upside-down") := input.facts["cans-upside-down"] if is_boolean(input.facts["cans-upside-down"])

fact_pairs contains [id, value] if {
	some id in ["water-off", "hose-wound", "cans-upside-down"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["water-off", "hose-wound", "cans-upside-down"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the water is off, and they checked it again
met contains "water-off" if facts["water-off"] == true

# (b) the hose is wound
met contains "hose-wound" if facts["hose-wound"] == true

# (c) the watering cans are upside down on the rack
met contains "cans-upside-down" if facts["cans-upside-down"] == true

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
#     "water-off": "The water is off when not in use:
#       double- and triple-check it before leaving."
#     "hose-wound": "The hose is kept wound when not in use."
#     "cans-upside-down": "Watering cans go upside down on the rack,
#       to prevent standing water where mosquitoes nest."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
