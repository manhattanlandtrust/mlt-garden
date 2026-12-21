# METADATA
# title: "Gardening organically"
# description: "Members eat what grows here."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#gardening-organically"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "gardening-organically"
#     title: "Gardening organically"
#     comments: "file://./comments.md#gardening-organically"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A member"
#     verb: "is"
#     action: "gardening as they should"
#     facts:
#       - id: "chemicals-used"
#         type: "yes-no"
#         label: "they use herbicides, chemical fertilizer,
#           human waste or pesticides"
#         negative: "they use none"
#     requirements:
#       - id: "organic"
#         condition:
#           match: "all"
#           tests: [{fact: "chemicals-used", is: false}]
#         reason: "Members follow organic gardening principles:
#           no herbicides, no chemical fertilizers, no human waste,
#           and no pesticides; otherwise their gardening privileges are
#           forfeited for the season."
#     standard: "operations.fairgarden.org/policies/organic"
package handbook.carver.policies["gardening-organically"]

import rego.v1

# METADATA
# title: "Gardening organically"
# description: "A member is gardening as they should only if they use none."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "chemicals-used"
#   standard: "operations.fairgarden.org/policies/organic"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# chemicals-used: whether they use herbicides, chemical fertilizer,
# human waste or pesticides; true or false
told_fact("chemicals-used") := input.facts["chemicals-used"] if is_boolean(input.facts["chemicals-used"])

fact_pairs contains ["chemicals-used", value] if value := told_fact("chemicals-used")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["chemicals-used"] if not "chemicals-used" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they use none
met contains "organic" if facts["chemicals-used"] == false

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
#     organic: "Members follow organic gardening principles:
#       no herbicides, no chemical fertilizers, no human waste,
#       and no pesticides; otherwise their gardening privileges are forfeited
#       for the season."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
