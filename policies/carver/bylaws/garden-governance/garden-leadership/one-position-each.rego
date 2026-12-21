# METADATA
# title: "One position each"
# description: "The work of leading the garden is shared."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#one-position-each"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "one-position-each"
#     title: "One position each"
#     comments: "file://./comments.md#one-position-each"
#     kind: "permission"
#     topic: "officers"
#     subject: "A member"
#     action: "hold an officer position"
#     facts:
#       - id: "holds-another-office"
#         type: "yes-no"
#         label: "they hold another officer position"
#         negative: "they hold no other"
#     requirements:
#       - id: "one"
#         condition:
#           match: "all"
#           tests: [{fact: "holds-another-office", is: false}]
#         reason: "No member may hold more than one officer position at the
#           same time."
#     standard: "membership.fairgarden.org/policies/holding-office"
package handbook.carver.policies["one-position-each"]

import rego.v1

# METADATA
# title: "One position each"
# description: >-
#   A member may hold an officer position only if they hold no other.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "holds-another-office"
#   standard: "membership.fairgarden.org/policies/holding-office"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# holds-another-office: whether they hold another officer position;
# true or false
told_fact("holds-another-office") := input.facts["holds-another-office"] if {
	is_boolean(input.facts["holds-another-office"])
}

fact_pairs contains ["holds-another-office", value] if value := told_fact("holds-another-office")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["holds-another-office"] if not "holds-another-office" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they hold no other
met contains "one" if facts["holds-another-office"] == false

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
#     one: "No member may hold more than one officer position at the same time."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
