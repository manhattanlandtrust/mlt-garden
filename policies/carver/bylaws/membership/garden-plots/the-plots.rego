# METADATA
# title: "The plots"
# description: >-
#   Everyone knows what a plot is, and keeps theirs from year to year.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-plots"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-plots"
#     title: "The plots"
#     comments: "file://./comments.md#the-plots"
#     kind: "statement"
#     topic: "spaces"
#     terms:
#       - id: "plot-size"
#         label: "A standard plot"
#         type: "text"
#         value: "8′ × 4′"
#     standard: "operations.fairgarden.org/policies/resource-terms"
package handbook.carver.policies["the-plots"]

import rego.v1

# METADATA
# title: "The plots"
# description: >-
#   A standard plot is 8′ × 4′. Members are given preference for their previous
#   plot each year, but may request a change. The garden keeps its shared beds
#   and common areas collectively, rather than assigning communal plots
#   to individuals.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "spaces"
#   terms:
#     - "plot-size"
#   standard: "operations.fairgarden.org/policies/resource-terms"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   A standard plot is 8′ × 4′. Members are given preference for their previous
#   plot each year, but may request a change. The garden keeps its shared beds
#   and common areas collectively, rather than assigning communal plots
#   to individuals.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# A standard plot
	"plot-size": "8′ × 4′",
}
