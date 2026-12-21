# METADATA
# title: "Dues in hardship"
# description: "Nobody is kept out of the garden by what they cannot afford."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#dues-in-hardship"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "dues-in-hardship"
#     title: "Dues in hardship"
#     comments: "file://./comments.md#dues-in-hardship"
#     kind: "choice"
#     topic: "money"
#     lead: "Someone interested in membership pays"
#     facts:
#       - id: "unable-to-afford"
#         type: "yes-no"
#         label: "they cannot afford the dues"
#         negative: "they can afford them"
#     outcomes:
#       - id: "dues"
#         label: "the dues"
#       - id: "arranged"
#         label: "as discussed case by case: more volunteer hours instead,
#           dues sponsored by other members, or donations"
#     cases:
#       - id: "hardship"
#         condition:
#           match: "all"
#           tests: [{fact: "unable-to-afford", is: true}]
#         outcome: "arranged"
#     otherwise: "dues"
#     standard: "membership.fairgarden.org/policies/dues-relief"
package handbook.carver.policies["dues-in-hardship"]

import rego.v1

# METADATA
# title: "Dues in hardship"
# description: >-
#   Someone interested in membership pays the first of these that applies:
#
#   (a) as discussed case by case: more volunteer hours instead,
#   dues sponsored by other members, or donations,
#   if they cannot afford the dues;
#
#   (b) the dues, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "money"
#   facts:
#     - "unable-to-afford"
#   standard: "membership.fairgarden.org/policies/dues-relief"
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# unable-to-afford: whether they cannot afford the dues; true or false
told_fact("unable-to-afford") := input.facts["unable-to-afford"] if is_boolean(input.facts["unable-to-afford"])

fact_pairs contains ["unable-to-afford", value] if value := told_fact("unable-to-afford")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["unable-to-afford"] if not "unable-to-afford" in told

# (a) as discussed case by case: more volunteer hours instead,
#     dues sponsored by other members, or donations,
#     if they cannot afford the dues
fits contains "hardship" if facts["unable-to-afford"] == true

default first_fit := "dues"

# The first case that fits is the answer, and otherwise the last.
first_fit := "arranged" if {
	"hardship" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
# METADATA
# custom:
#   labels:
#     dues: "the dues"
#     arranged: "as discussed case by case: more volunteer hours instead,
#       dues sponsored by other members, or donations"
labels := said.custom.labels if said := rego.metadata.rule()
