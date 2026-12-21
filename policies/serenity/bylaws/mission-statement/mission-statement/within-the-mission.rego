# METADATA
# title: "Within the garden’s mission"
# description: >-
#   The garden is a place to grow, and to bring the community together,
#   safely and peacefully.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#within-the-gardens-mission"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "within-the-mission"
#     title: "Within the garden’s mission"
#     comments: "file://./comments.md#within-the-gardens-mission"
#     kind: "permission"
#     topic: "other"
#     subject: "Something the garden does"
#     verb: "is"
#     action: "within its mission"
#     facts:
#       - id: "purpose"
#         type: "choice"
#         label: "what it is for"
#         choices:
#           - {id: "growing", label: "growing plants, flowers and vegetables"}
#           - {id: "community", label: "a community event or cultural activity"}
#           - {id: "other", label: "something else"}
#     requirements:
#       - id: "growing-and-gathering"
#         condition:
#           match: "all"
#           tests: [{fact: "purpose", among: ["growing", "community"]}]
#         reason: "The garden is a place to grow plants, flowers and vegetables,
#           and to promote community events and cultural activities, in a safe,
#           peaceful and creative environment."
#     standard: "procedure.fairgarden.org/policies/mission"
package handbook.serenity.policies["within-the-mission"]

import rego.v1

# METADATA
# title: "Within the garden’s mission"
# description: >-
#   Something the garden does is within its mission only
#   if what it is for is growing plants, flowers and vegetables
#   or a community event or cultural activity.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "other"
#   facts:
#     - "purpose"
#   standard: "procedure.fairgarden.org/policies/mission"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# purpose: what it is for; one of growing, community, other
told_fact("purpose") := input.facts.purpose if {
	is_string(input.facts.purpose)
	input.facts.purpose in {"growing", "community", "other"}
}

fact_pairs contains ["purpose", value] if value := told_fact("purpose")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["purpose"] if not "purpose" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) what it is for is growing plants, flowers and vegetables
#     or a community event or cultural activity
met contains "growing-and-gathering" if facts.purpose in {"growing", "community"}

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
#     "growing-and-gathering": "The garden is a place to grow plants,
#       flowers and vegetables, and to promote community events
#       and cultural activities, in a safe, peaceful and creative environment."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
