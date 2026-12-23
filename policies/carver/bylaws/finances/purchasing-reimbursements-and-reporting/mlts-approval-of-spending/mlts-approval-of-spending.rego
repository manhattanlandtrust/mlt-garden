# METADATA
# title: "MLT’s approval of spending"
# description: >-
#   MLT holds the garden’s funds as its fiscal sponsor,
#   and answers for how they are spent.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#mlts-approval-of-spending"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "mlts-approval-of-spending"
#     title: "MLT’s approval of spending"
#     comments: "file://./comments.md#mlts-approval-of-spending"
#     kind: "permission"
#     topic: "money"
#     subject: "A purchase or reimbursement"
#     action: "be paid"
#     facts:
#       - id: "mlt-approved"
#         type: "yes-no"
#         label: "MLT approved it"
#         negative: "MLT did not approve it"
#       - id: "within-sub-account-threshold"
#         type: "yes-no"
#         label: "it is from a garden sub-account,
#           and no more than the threshold MLT sets"
#         negative: "it is from MLT’s main account,
#           or above the threshold MLT sets"
#       - id: "paid-by-check"
#         type: "yes-no"
#         label: "it is paid by a check from the sub-account"
#         negative: "it is not paid by a check from the sub-account"
#       - id: "signers"
#         type: "number"
#         label: "the number of authorized signers who signed the check"
#     requirements:
#       - id: "approved"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "mlt-approved", is: true}
#             - {fact: "within-sub-account-threshold", is: true}
#         reason: "Under MLT’s main account, every request goes through MLT;
#           under a garden sub-account, MLT approves those above the threshold
#           it sets."
#       - id: "signed"
#         condition:
#           match: "all"
#           tests: [{fact: "signers", compare: "at-least", to: {number: 2}}]
#         unless: {match: "all", tests: [{fact: "paid-by-check", is: false}]}
#         reason: "Each check takes any two of the four authorized signers,
#           two from MLT and two from the Garden."
package handbook.carver.policies["mlts-approval-of-spending"]

import rego.v1

# METADATA
# title: "MLT’s approval of spending"
# description: "A purchase or reimbursement may be paid only
#   if all of these are true:\n(a) at least one of these is true:\n      (i) MLT
#   approved it;\n      (ii) it is from a garden sub-account,
#   and no more than the threshold MLT sets;\n(b) the number of authorized
#   signers who signed the check is at least 2, unless it is not paid by a check
#   from the sub-account."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "mlt-approved"
#     - "within-sub-account-threshold"
#     - "paid-by-check"
#     - "signers"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# mlt-approved: whether MLT approved it; true or false
# within-sub-account-threshold: whether it is from a garden sub-account,
# and no more than the threshold MLT sets; true or false
# paid-by-check: whether it is paid by a check from the sub-account;
# true or false
# signers: the number of authorized signers who signed the check; a number
told_fact("mlt-approved") := input.facts["mlt-approved"] if is_boolean(input.facts["mlt-approved"])

told_fact("within-sub-account-threshold") := input.facts["within-sub-account-threshold"] if {
	is_boolean(input.facts["within-sub-account-threshold"])
}

told_fact("paid-by-check") := input.facts["paid-by-check"] if is_boolean(input.facts["paid-by-check"])

told_fact("signers") := input.facts.signers if is_number(input.facts.signers)

fact_pairs contains [id, value] if {
	some id in ["mlt-approved", "within-sub-account-threshold", "paid-by-check", "signers"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["mlt-approved", "within-sub-account-threshold", "paid-by-check", "signers"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) MLT approved it;
#       (ii) it is from a garden sub-account, and no more than the threshold
#            MLT sets
met contains "approved" if facts["mlt-approved"] == true

met contains "approved" if facts["within-sub-account-threshold"] == true

# (b) the number of authorized signers who signed the check is at least 2,
#     unless it is not paid by a check from the sub-account
met contains "signed" if facts.signers >= 2

# When (b) is not asked.
waived contains "signed" if facts["paid-by-check"] == false

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
	not id in waived
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     approved: "Under MLT’s main account, every request goes through MLT;
#       under a garden sub-account, MLT approves those above the threshold
#       it sets."
#     signed: "Each check takes any two of the four authorized signers,
#       two from MLT and two from the Garden."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
