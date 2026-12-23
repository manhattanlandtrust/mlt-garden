# METADATA
# title: "Storing personal items"
# description: "The shed and the garden are kept clear for everyone."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#storing-personal-items"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "storing-personal-items"
#     title: "Storing personal items"
#     comments: "file://./comments.md#storing-personal-items"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A member"
#     action: "store a personal item in the garden"
#     facts:
#       - id: "storage-allowed"
#         type: "yes-no"
#         label: "they had permission first"
#         negative: "they did not"
#     requirements:
#       - id: "permission"
#         condition:
#           match: "all"
#           tests: [{fact: "storage-allowed", is: true}]
#         reason: "Not without prior permission."
#     standard: "operations.fairgarden.org/policies/personal-storage"
package handbook.carver.policies["storing-personal-items"]

import rego.v1

# METADATA
# title: "Storing personal items"
# description: >-
#   A member may store a personal item in the garden only
#   if they had permission first.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "storage-allowed"
#   standard: "operations.fairgarden.org/policies/personal-storage"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# storage-allowed: whether they had permission first; true or false
told_fact("storage-allowed") := input.facts["storage-allowed"] if is_boolean(input.facts["storage-allowed"])

fact_pairs contains ["storage-allowed", value] if value := told_fact("storage-allowed")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["storage-allowed"] if not "storage-allowed" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they had permission first
met contains "permission" if facts["storage-allowed"] == true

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
#   reason_words: {permission: "Not without prior permission."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
