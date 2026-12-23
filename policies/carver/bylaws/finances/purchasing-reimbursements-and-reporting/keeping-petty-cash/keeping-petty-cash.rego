# METADATA
# title: "Keeping petty cash"
# description: >-
#   Small, immediate costs can be paid at once, and every one is accounted for.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#keeping-petty-cash"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "keeping-petty-cash"
#     title: "Keeping petty cash"
#     comments: "file://./comments.md#keeping-petty-cash"
#     kind: "permission"
#     topic: "money"
#     subject: "The garden"
#     action: "keep a petty-cash fund"
#     facts:
#       - id: "petty-cash-approved"
#         type: "yes-no"
#         label: "MLT approved it"
#         negative: "MLT has not"
#       - id: "fund-size"
#         type: "money"
#         label: "the size of the fund"
#     requirements:
#       - id: "approved"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "petty-cash-approved", is: true}
#             - {fact: "fund-size", compare: "at-most", to: {number: 100}}
#         reason: "With MLT’s approval, up to $100,
#           for small immediate expenses; every transaction is logged
#           and reported to MLT."
#     standard: "finances.fairgarden.org/policies/petty-cash-fund"
#     covers: "garden-petty-cash"
package handbook.carver.policies["keeping-petty-cash"]

import rego.v1

# METADATA
# title: "Keeping petty cash"
# description: >-
#   The garden may keep a petty-cash fund only if all of these are true:
#     (i) MLT approved it;
#     (ii) the size of the fund is at most $100.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "petty-cash-approved"
#     - "fund-size"
#   standard: "finances.fairgarden.org/policies/petty-cash-fund"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# petty-cash-approved: whether MLT approved it; true or false
# fund-size: the size of the fund; an amount
told_fact("petty-cash-approved") := input.facts["petty-cash-approved"] if is_boolean(input.facts["petty-cash-approved"])

told_fact("fund-size") := input.facts["fund-size"] if is_number(input.facts["fund-size"])

fact_pairs contains [id, value] if {
	some id in ["petty-cash-approved", "fund-size"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["petty-cash-approved", "fund-size"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) MLT approved it;
#       (ii) the size of the fund is at most $100
met contains "approved" if {
	facts["petty-cash-approved"] == true
	facts["fund-size"] <= 100
}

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
#     approved: "With MLT’s approval, up to $100, for small immediate expenses;
#       every transaction is logged and reported to MLT."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
