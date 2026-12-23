# METADATA
# title: "Who a membership is for"
# description: >-
#   Each adult, or a household together, has a membership of their own.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-a-membership-is-for"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "who-a-membership-is-for"
#     title: "Who a membership is for"
#     comments: "file://./comments.md#who-a-membership-is-for"
#     kind: "permission"
#     topic: "membership"
#     subject: "A membership"
#     action: "be held"
#     facts:
#       - id: "adult-or-household"
#         type: "yes-no"
#         label: "an adult holds it for themselves, or a household holds it"
#         negative: "neither an adult nor a household holds it"
#     requirements:
#       - id: "adult-or-household"
#         condition:
#           match: "all"
#           tests: [{fact: "adult-or-household", is: true}]
#         reason: "Adults join as individual members;
#           a household may hold a membership."
package handbook.carver.policies["who-a-membership-is-for"]

import rego.v1

# METADATA
# title: "Who a membership is for"
# description: >-
#   A membership may be held only if an adult holds it for themselves,
#   or a household holds it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "adult-or-household"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# adult-or-household: whether an adult holds it for themselves,
# or a household holds it; true or false
told_fact("adult-or-household") := input.facts["adult-or-household"] if is_boolean(input.facts["adult-or-household"])

fact_pairs contains ["adult-or-household", value] if value := told_fact("adult-or-household")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["adult-or-household"] if not "adult-or-household" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) an adult holds it for themselves, or a household holds it
met contains "adult-or-household" if facts["adult-or-household"] == true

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
#     "adult-or-household": "Adults join as individual members;
#       a household may hold a membership."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
