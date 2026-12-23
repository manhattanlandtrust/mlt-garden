# METADATA
# title: "Tending only your own"
# description: "Each plot is its holder’s."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#tending-only-your-own"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "tending-only-your-own"
#     title: "Tending only your own"
#     comments: "file://./comments.md#tending-only-your-own"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A member"
#     action: "harvest or tend a plot"
#     facts:
#       - id: "own-resource"
#         type: "yes-no"
#         label: "it is their own plot"
#         negative: "it is someone else’s"
#       - id: "owner-permission"
#         type: "yes-no"
#         label: "its owner gave permission"
#         negative: "its owner did not"
#     requirements:
#       - id: "own"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "own-resource", is: true}
#             - {fact: "owner-permission", is: true}
#         reason: "Harvesting or tending any plot but your own,
#           without its owner’s permission, is prohibited."
#     standard: "operations.fairgarden.org/policies/others-resources"
package handbook.carver.policies["tending-only-your-own"]

import rego.v1

# METADATA
# title: "Tending only your own"
# description: >-
#   A member may harvest or tend a plot only if at least one of these is true:
#     (i) it is their own plot;
#     (ii) its owner gave permission.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "own-resource"
#     - "owner-permission"
#   standard: "operations.fairgarden.org/policies/others-resources"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# own-resource: whether it is their own plot; true or false
# owner-permission: whether its owner gave permission; true or false
told_fact("own-resource") := input.facts["own-resource"] if is_boolean(input.facts["own-resource"])

told_fact("owner-permission") := input.facts["owner-permission"] if is_boolean(input.facts["owner-permission"])

fact_pairs contains [id, value] if {
	some id in ["own-resource", "owner-permission"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["own-resource", "owner-permission"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) it is their own plot;
#       (ii) its owner gave permission
met contains "own" if facts["own-resource"] == true

met contains "own" if facts["owner-permission"] == true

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
#     own: "Harvesting or tending any plot but your own,
#       without its owner’s permission, is prohibited."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
