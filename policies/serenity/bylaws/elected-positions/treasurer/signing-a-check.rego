# METADATA
# title: "Signing a check"
# description: "No one officer spends the garden’s money alone."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#signing-a-check"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "signing-a-check"
#     title: "Signing a check"
#     comments: "file://./comments.md#signing-a-check"
#     kind: "permission"
#     topic: "money"
#     subject: "A check"
#     action: "be paid"
#     facts:
#       - id: "authorized-signatures"
#         type: "number"
#         label: "the number of officers who signed"
#     requirements:
#       - id: "signed"
#         condition:
#           match: "all"
#           tests:
#             - fact: "authorized-signatures"
#               compare: "at-least"
#               to: {number: 2}
#         reason: "The treasurer signs every check along with the other
#           officers: there are always at least two signatures."
#     standard: "finances.fairgarden.org/policies/check-signing"
package handbook.serenity.policies["signing-a-check"]

import rego.v1

# METADATA
# title: "Signing a check"
# description: >-
#   A check may be paid only if the number of officers who signed is at least 2.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "authorized-signatures"
#   standard: "finances.fairgarden.org/policies/check-signing"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# authorized-signatures: the number of officers who signed; a number
told_fact("authorized-signatures") := input.facts["authorized-signatures"] if {
	is_number(input.facts["authorized-signatures"])
}

fact_pairs contains ["authorized-signatures", value] if value := told_fact("authorized-signatures")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["authorized-signatures"] if not "authorized-signatures" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of officers who signed is at least 2
met contains "signed" if facts["authorized-signatures"] >= 2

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
#     signed: "The treasurer signs every check along with the other officers:
#       there are always at least two signatures."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
