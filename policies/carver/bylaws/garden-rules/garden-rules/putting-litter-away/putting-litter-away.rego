# METADATA
# title: "Putting litter away"
# description: >-
#   Nothing draws pests or rodents, and what can rot goes back to the soil.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#putting-litter-away"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "putting-litter-away"
#     title: "Putting litter away"
#     comments: "file://./comments.md#putting-litter-away"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Litter or garden waste"
#     verb: "is"
#     action: "put away as it should be"
#     facts:
#       - id: "bagged-and-closed"
#         type: "yes-no"
#         label: "the litter is in a trash bag, closed"
#         negative: "the litter is loose, or its bag is open"
#       - id: "plants-composted"
#         type: "yes-no"
#         label: "the sticks, weeds and leaves are in the compost"
#         negative: "there are sticks, weeds or leaves in the trash"
#     requirements:
#       - id: "bagged-and-closed"
#         condition:
#           match: "all"
#           tests: [{fact: "bagged-and-closed", is: true}]
#         reason: "Litter goes in trash bags, closed to prevent pests
#           or rodents."
#       - id: "plants-composted"
#         condition:
#           match: "all"
#           tests: [{fact: "plants-composted", is: true}]
#         reason: "Sticks, weeds and leaves go to compost, not the trash."
package handbook.carver.policies["putting-litter-away"]

import rego.v1

# METADATA
# title: "Putting litter away"
# description: >-
#   Litter or garden waste is put away as it should be only
#   if all of these are true:
#
#   (a) the litter is in a trash bag, closed;
#
#   (b) the sticks, weeds and leaves are in the compost.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "bagged-and-closed"
#     - "plants-composted"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# bagged-and-closed: whether the litter is in a trash bag, closed; true or false
# plants-composted: whether the sticks, weeds and leaves are in the compost;
# true or false
told_fact("bagged-and-closed") := input.facts["bagged-and-closed"] if is_boolean(input.facts["bagged-and-closed"])

told_fact("plants-composted") := input.facts["plants-composted"] if is_boolean(input.facts["plants-composted"])

fact_pairs contains [id, value] if {
	some id in ["bagged-and-closed", "plants-composted"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["bagged-and-closed", "plants-composted"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the litter is in a trash bag, closed
met contains "bagged-and-closed" if facts["bagged-and-closed"] == true

# (b) the sticks, weeds and leaves are in the compost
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
#     "bagged-and-closed": "Litter goes in trash bags,
#       closed to prevent pests or rodents."
#     "plants-composted": "Sticks, weeds and leaves go to compost,
#       not the trash."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
