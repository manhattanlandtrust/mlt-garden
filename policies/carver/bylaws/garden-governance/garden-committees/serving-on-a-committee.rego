# METADATA
# title: "Serving on a committee"
# description: "Every member takes a part in the garden’s work."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#serving-on-a-committee"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "serving-on-a-committee"
#     title: "Serving on a committee"
#     comments: "file://./comments.md#serving-on-a-committee"
#     kind: "permission"
#     topic: "meetings"
#     subject: "A member"
#     verb: "is"
#     action: "taking their part"
#     facts:
#       - id: "on-a-committee"
#         type: "yes-no"
#         label: "they are on a committee"
#         negative: "they are on none"
#       - id: "on-the-executive"
#         type: "yes-no"
#         label: "they serve on the Executive Committee"
#         negative: "they do not"
#     requirements:
#       - id: "on-one"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "on-a-committee", is: true}
#             - {fact: "on-the-executive", is: true}
#         reason: "Each member joins one of the five committees,
#           or serves on the Executive Committee;
#           joining one never stops them helping others."
#     standard: "membership.fairgarden.org/policies/committee-service"
package handbook.carver.policies["serving-on-a-committee"]

import rego.v1

# METADATA
# title: "Serving on a committee"
# description: >-
#   A member is taking their part only if at least one of these is true:
#     (i) they are on a committee;
#     (ii) they serve on the Executive Committee.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "on-a-committee"
#     - "on-the-executive"
#   standard: "membership.fairgarden.org/policies/committee-service"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# on-a-committee: whether they are on a committee; true or false
# on-the-executive: whether they serve on the Executive Committee; true or false
told_fact("on-a-committee") := input.facts["on-a-committee"] if is_boolean(input.facts["on-a-committee"])

told_fact("on-the-executive") := input.facts["on-the-executive"] if is_boolean(input.facts["on-the-executive"])

fact_pairs contains [id, value] if {
	some id in ["on-a-committee", "on-the-executive"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["on-a-committee", "on-the-executive"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) they are on a committee;
#       (ii) they serve on the Executive Committee
met contains "on-one" if facts["on-a-committee"] == true

met contains "on-one" if facts["on-the-executive"] == true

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
#     "on-one": "Each member joins one of the five committees,
#       or serves on the Executive Committee; joining one never stops them
#       helping others."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
