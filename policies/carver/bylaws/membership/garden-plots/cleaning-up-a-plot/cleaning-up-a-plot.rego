# METADATA
# title: "Cleaning up a plot"
# description: "Plots are ready for the next season."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#cleaning-up-a-plot"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "cleaning-up-a-plot"
#     title: "Cleaning up a plot"
#     comments: "file://./comments.md#cleaning-up-a-plot"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A member"
#     action: "count on keeping their plot next season"
#     facts:
#       - id: "cleaned-up"
#         type: "yes-no"
#         label: "they cleaned up their plot in time"
#         negative: "they did not"
#     requirements:
#       - id: "cleaned"
#         condition: {match: "all", tests: [{fact: "cleaned-up", is: true}]}
#         reason: "Plot cleanup is completed by the end of the season;
#           otherwise the plot may be lost the next season."
#     standard: "operations.fairgarden.org/policies/cleanup-deadline"
package handbook.carver.policies["cleaning-up-a-plot"]

import rego.v1

# METADATA
# title: "Cleaning up a plot"
# description: >-
#   A member may count on keeping their plot next season only
#   if they cleaned up their plot in time.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "cleaned-up"
#   standard: "operations.fairgarden.org/policies/cleanup-deadline"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# cleaned-up: whether they cleaned up their plot in time; true or false
told_fact("cleaned-up") := input.facts["cleaned-up"] if is_boolean(input.facts["cleaned-up"])

fact_pairs contains ["cleaned-up", value] if value := told_fact("cleaned-up")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["cleaned-up"] if not "cleaned-up" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they cleaned up their plot in time
met contains "cleaned" if facts["cleaned-up"] == true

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
#     cleaned: "Plot cleanup is completed by the end of the season;
#       otherwise the plot may be lost the next season."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
