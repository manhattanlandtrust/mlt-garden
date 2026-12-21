# METADATA
# title: "Opening the gate"
# description: "Whenever a member is working there, the community can come in."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#opening-the-gate"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "opening-the-gate"
#     title: "Opening the gate"
#     comments: "file://./comments.md#opening-the-gate"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A member working in the garden"
#     action: "keep the gate closed"
#     facts:
#       - id: "minutes-working"
#         type: "number"
#         label: "how long they are working there"
#         unit: "minutes"
#       - id: "daylight"
#         type: "yes-no"
#         label: "it is daylight"
#         negative: "it is after sunset"
#     requirements:
#       - id: "short-or-dark"
#         condition:
#           match: "any"
#           tests:
#             - fact: "minutes-working"
#               compare: "less-than"
#               to: {number: 31}
#             - fact: "daylight"
#               is: false
#         reason: "Working more than 30 minutes in daylight,
#           members generally keep the gate open;
#           after sunset they may close it, as their safety
#           and comfort require."
#     standard: "operations.fairgarden.org/policies/open-gate"
package handbook.carver.policies["opening-the-gate"]

import rego.v1

# METADATA
# title: "Opening the gate"
# description: >-
#   A member working in the garden may keep the gate closed only
#   if at least one of these is true:
#     (i) how long they are working there is less than 31 minutes;
#     (ii) it is after sunset.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "minutes-working"
#     - "daylight"
#   standard: "operations.fairgarden.org/policies/open-gate"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# minutes-working: how long they are working there; a number of minutes
# daylight: whether it is daylight; true or false
told_fact("minutes-working") := input.facts["minutes-working"] if is_number(input.facts["minutes-working"])

told_fact("daylight") := input.facts.daylight if is_boolean(input.facts.daylight)

fact_pairs contains [id, value] if {
	some id in ["minutes-working", "daylight"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["minutes-working", "daylight"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) how long they are working there is less than 31 minutes;
#       (ii) it is after sunset
met contains "short-or-dark" if facts["minutes-working"] < 31

met contains "short-or-dark" if facts.daylight == false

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
#     "short-or-dark": "Working more than 30 minutes in daylight,
#       members generally keep the gate open; after sunset they may close it,
#       as their safety and comfort require."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
