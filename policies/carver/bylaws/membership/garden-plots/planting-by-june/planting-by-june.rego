# METADATA
# title: "Planting by June"
# description: "Every plot is used, or goes to someone who will use it."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#planting-by-june"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "planting-by-june"
#     title: "Planting by June"
#     comments: "file://./comments.md#planting-by-june"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A member"
#     action: "keep their plot and fees"
#     facts:
#       - id: "planted"
#         type: "yes-no"
#         label: "they tended or started planting it in time"
#         negative: "they did not"
#     requirements:
#       - id: "planted"
#         condition: {match: "all", tests: [{fact: "planted", is: true}]}
#         reason: "Every plot is tended, or planting started, by June 1;
#           a member joining after June 1, within 2 weeks of joining.
#           Otherwise the plot and fees are forfeited."
#     standard: "operations.fairgarden.org/policies/planting-deadline"
package handbook.carver.policies["planting-by-june"]

import rego.v1

# METADATA
# title: "Planting by June"
# description: >-
#   A member may keep their plot and fees only if they tended
#   or started planting it in time.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "planted"
#   standard: "operations.fairgarden.org/policies/planting-deadline"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# planted: whether they tended or started planting it in time; true or false
told_fact("planted") := input.facts.planted if is_boolean(input.facts.planted)

fact_pairs contains ["planted", value] if value := told_fact("planted")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["planted"] if not "planted" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they tended or started planting it in time
met contains "planted" if facts.planted == true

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
#     planted: "Every plot is tended, or planting started, by June 1;
#       a member joining after June 1, within 2 weeks of joining.
#       Otherwise the plot and fees are forfeited."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
