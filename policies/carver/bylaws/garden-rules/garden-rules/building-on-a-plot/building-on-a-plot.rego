# METADATA
# title: "Building on a plot"
# description: "Nothing built on a plot shades or crowds its neighbors."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#building-on-a-plot"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "building-on-a-plot"
#     title: "Building on a plot"
#     comments: "file://./comments.md#building-on-a-plot"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A structure or enhancement on a plot"
#     action: "be built"
#     facts:
#       - id: "structure-approved"
#         type: "yes-no"
#         label: "it was approved first"
#         negative: "it was not"
#       - id: "structure-height"
#         type: "number"
#         label: "its height"
#         unit: "feet"
#     requirements:
#       - id: "approved"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "structure-approved", is: true}
#             - {fact: "structure-height", compare: "at-most", to: {number: 5}}
#         reason: "Only with prior approval, and no trellis
#           or enhancement taller than 5 feet; the two-notice,
#           ten-day process applies to one unapproved, or an unsightly plot."
#     standard: "operations.fairgarden.org/policies/structures"
package handbook.carver.policies["building-on-a-plot"]

import rego.v1

# METADATA
# title: "Building on a plot"
# description: >-
#   A structure or enhancement on a plot may be built only
#   if all of these are true:
#     (i) it was approved first;
#     (ii) its height is at most 5 feet.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "structure-approved"
#     - "structure-height"
#   standard: "operations.fairgarden.org/policies/structures"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# structure-approved: whether it was approved first; true or false
# structure-height: its height; a number of feet
told_fact("structure-approved") := input.facts["structure-approved"] if is_boolean(input.facts["structure-approved"])

told_fact("structure-height") := input.facts["structure-height"] if is_number(input.facts["structure-height"])

fact_pairs contains [id, value] if {
	some id in ["structure-approved", "structure-height"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["structure-approved", "structure-height"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) it was approved first;
#       (ii) its height is at most 5 feet
met contains "approved" if {
	facts["structure-approved"] == true
	facts["structure-height"] <= 5
}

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
#     approved: "Only with prior approval, and no trellis
#       or enhancement taller than 5 feet; the two-notice,
#       ten-day process applies to one unapproved, or an unsightly plot."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
