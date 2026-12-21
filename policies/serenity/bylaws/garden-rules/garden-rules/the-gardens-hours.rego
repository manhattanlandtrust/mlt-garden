# METADATA
# title: "The garden’s hours"
# description: "The garden closes at night, except to its members."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-gardens-hours"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-gardens-hours"
#     title: "The garden’s hours"
#     comments: "file://./comments.md#the-gardens-hours"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Someone"
#     action: "be in the garden at that hour"
#     facts:
#       - id: "is-member"
#         type: "yes-no"
#         label: "they are a garden member"
#         negative: "they are not a garden member"
#       - id: "hour"
#         type: "number"
#         label: "the hour, on a 24-hour clock"
#         help: "19.5 is 7:30 pm"
#     requirements:
#       - id: "closing"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "is-member", is: true}
#             - {fact: "hour", compare: "less-than", to: {number: 21}}
#         reason: "The official closing hour is 9:00 pm,
#           except for garden members."
#     standard: "operations.fairgarden.org/policies/hours-of-use"
package handbook.serenity.policies["the-gardens-hours"]

import rego.v1

# METADATA
# title: "The garden’s hours"
# description: >-
#   Someone may be in the garden at that hour only
#   if at least one of these is true:
#     (i) they are a garden member;
#     (ii) the hour, on a 24-hour clock is less than 21.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "is-member"
#     - "hour"
#   standard: "operations.fairgarden.org/policies/hours-of-use"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# is-member: whether they are a garden member; true or false
# hour: the hour, on a 24-hour clock; a number
told_fact("is-member") := input.facts["is-member"] if is_boolean(input.facts["is-member"])

told_fact("hour") := input.facts.hour if is_number(input.facts.hour)

fact_pairs contains [id, value] if {
	some id in ["is-member", "hour"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["is-member", "hour"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) they are a garden member;
#       (ii) the hour, on a 24-hour clock is less than 21
met contains "closing" if facts["is-member"] == true

met contains "closing" if facts.hour < 21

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
#     closing: "The official closing hour is 9:00 pm,
#       except for garden members."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
