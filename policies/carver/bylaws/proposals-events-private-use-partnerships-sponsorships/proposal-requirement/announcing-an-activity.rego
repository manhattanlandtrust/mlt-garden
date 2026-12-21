# METADATA
# title: "Announcing an activity"
# description: >-
#   Nothing is promoted as the garden’s until the garden has agreed to it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#announcing-an-activity"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "announcing-an-activity"
#     title: "Announcing an activity"
#     comments: "file://./comments.md#announcing-an-activity"
#     kind: "permission"
#     topic: "events"
#     subject: "An activity"
#     action: "be announced, promoted, or scheduled as an official
#       garden activity"
#     facts:
#       - id: "activity-approved"
#         type: "yes-no"
#         label: "it has been approved"
#         negative: "it has not"
#     requirements:
#       - id: "approved"
#         condition:
#           match: "all"
#           tests: [{fact: "activity-approved", is: true}]
#         reason: "Not until it is approved."
#     standard: "events.fairgarden.org/policies/announcements"
package handbook.carver.policies["announcing-an-activity"]

import rego.v1

# METADATA
# title: "Announcing an activity"
# description: >-
#   An activity may be announced, promoted, or scheduled as an official garden
#   activity only if it has been approved.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "events"
#   facts:
#     - "activity-approved"
#   standard: "events.fairgarden.org/policies/announcements"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# activity-approved: whether it has been approved; true or false
told_fact("activity-approved") := input.facts["activity-approved"] if is_boolean(input.facts["activity-approved"])

fact_pairs contains ["activity-approved", value] if value := told_fact("activity-approved")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["activity-approved"] if not "activity-approved" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it has been approved
met contains "approved" if facts["activity-approved"] == true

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
#   reason_words: {approved: "Not until it is approved."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
