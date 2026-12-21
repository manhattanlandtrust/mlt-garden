# METADATA
# title: "Changing the garden"
# description: "The garden looks as the members together want it to."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#changing-the-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "changing-the-garden"
#     title: "Changing the garden"
#     comments: "file://./comments.md#changing-the-garden"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A design plan or structural addition"
#     action: "go ahead"
#     facts:
#       - id: "design-approved"
#         type: "yes-no"
#         label: "the general membership approved it"
#         negative: "the general membership has not approved it"
#     requirements:
#       - id: "approved"
#         condition:
#           match: "all"
#           tests: [{fact: "design-approved", is: true}]
#         reason: "Any design plans or structural additions must be approved by
#           the general membership."
#     standard: "operations.fairgarden.org/policies/design-approval"
package handbook.serenity.policies["changing-the-garden"]

import rego.v1

# METADATA
# title: "Changing the garden"
# description: >-
#   A design plan or structural addition may go ahead only
#   if the general membership approved it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "design-approved"
#   standard: "operations.fairgarden.org/policies/design-approval"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# design-approved: whether the general membership approved it; true or false
told_fact("design-approved") := input.facts["design-approved"] if is_boolean(input.facts["design-approved"])

fact_pairs contains ["design-approved", value] if value := told_fact("design-approved")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["design-approved"] if not "design-approved" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the general membership approved it
met contains "approved" if facts["design-approved"] == true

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
#     approved: "Any design plans or structural additions must be approved by
#       the general membership."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
