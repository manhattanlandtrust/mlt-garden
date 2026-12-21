# METADATA
# title: "Reimbursing a member"
# description: >-
#   A member who spends for the garden, as agreed, gets it back, quickly.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#reimbursing-a-member"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "reimbursing-a-member"
#     title: "Reimbursing a member"
#     comments: "file://./comments.md#reimbursing-a-member"
#     kind: "permission"
#     topic: "money"
#     subject: "A member"
#     action: "be reimbursed"
#     facts:
#       - id: "approved-first"
#         type: "yes-no"
#         label: "the purchase was approved in advance"
#         negative: "it was not approved first"
#       - id: "receipt-given"
#         type: "yes-no"
#         label: "they gave the receipt"
#         negative: "there is no receipt"
#     requirements:
#       - id: "approved"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "approved-first", is: true}
#             - {fact: "receipt-given", is: true}
#         reason: "Only for a purchase approved in advance, with its receipt,
#           which is kept with the financial records;
#           a member who buys without approval does so at their own expense.
#           Approved reimbursements are paid within 14 days,
#           or the reimbursee is told when, for amounts over $100."
#     standard: "finances.fairgarden.org/policies/reimbursement"
package handbook.carver.policies["reimbursing-a-member"]

import rego.v1

# METADATA
# title: "Reimbursing a member"
# description: >-
#   A member may be reimbursed only if all of these are true:
#     (i) the purchase was approved in advance;
#     (ii) they gave the receipt.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "approved-first"
#     - "receipt-given"
#   standard: "finances.fairgarden.org/policies/reimbursement"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# approved-first: whether the purchase was approved in advance; true or false
# receipt-given: whether they gave the receipt; true or false
told_fact("approved-first") := input.facts["approved-first"] if is_boolean(input.facts["approved-first"])

told_fact("receipt-given") := input.facts["receipt-given"] if is_boolean(input.facts["receipt-given"])

fact_pairs contains [id, value] if {
	some id in ["approved-first", "receipt-given"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["approved-first", "receipt-given"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) the purchase was approved in advance;
#       (ii) they gave the receipt
met contains "approved" if {
	facts["approved-first"] == true
	facts["receipt-given"] == true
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
#     approved: "Only for a purchase approved in advance, with its receipt,
#       which is kept with the financial records;
#       a member who buys without approval does so at their own expense.
#       Approved reimbursements are paid within 14 days,
#       or the reimbursee is told when, for amounts over $100."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
