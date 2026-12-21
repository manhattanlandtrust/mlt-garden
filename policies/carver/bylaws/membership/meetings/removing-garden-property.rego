# METADATA
# title: "Removing garden property"
# description: >-
#   Nothing of the garden’s goes without the members agreeing,
#   and its owner warned.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#removing-garden-property"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "removing-garden-property"
#     title: "Removing garden property"
#     comments: "file://./comments.md#removing-garden-property"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Garden property"
#     action: "be removed"
#     facts:
#       - id: "members-voted"
#         type: "yes-no"
#         label: "the members voted to remove it"
#         negative: "there was no vote"
#       - id: "warnings"
#         type: "number"
#         label: "the times its owner was warned"
#     requirements:
#       - id: "voted"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "members-voted", is: true}
#             - {fact: "warnings", compare: "at-least", to: {number: 1}}
#         reason: "The garden votes before removing any garden property,
#           and warns its original owner first."
#     standard: "operations.fairgarden.org/policies/abandoned-items"
package handbook.carver.policies["removing-garden-property"]

import rego.v1

# METADATA
# title: "Removing garden property"
# description: >-
#   Garden property may be removed only if all of these are true:
#     (i) the members voted to remove it;
#     (ii) the times its owner was warned is at least 1.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "members-voted"
#     - "warnings"
#   standard: "operations.fairgarden.org/policies/abandoned-items"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# members-voted: whether the members voted to remove it; true or false
# warnings: the times its owner was warned; a number
told_fact("members-voted") := input.facts["members-voted"] if is_boolean(input.facts["members-voted"])

told_fact("warnings") := input.facts.warnings if is_number(input.facts.warnings)

fact_pairs contains [id, value] if {
	some id in ["members-voted", "warnings"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["members-voted", "warnings"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) the members voted to remove it;
#       (ii) the times its owner was warned is at least 1
met contains "voted" if {
	facts["members-voted"] == true
	facts.warnings >= 1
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
#     voted: "The garden votes before removing any garden property,
#       and warns its original owner first."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
