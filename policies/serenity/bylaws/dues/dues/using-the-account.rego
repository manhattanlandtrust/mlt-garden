# METADATA
# title: "Using the garden’s account"
# description: >-
#   The garden’s money is kept in its own account,
#   and no one officer can take it out alone.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#using-the-gardens-account"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "using-the-account"
#     title: "Using the garden’s account"
#     comments: "file://./comments.md#using-the-gardens-account"
#     kind: "permission"
#     topic: "money"
#     subject: "Money from the garden’s account"
#     action: "be withdrawn, or a new account opened"
#     facts:
#       - id: "authorized-signatures"
#         type: "number"
#         label: "the number of officers who signed"
#       - id: "opening-an-account"
#         type: "yes-no"
#         label: "it opens a new account"
#         negative: "it withdraws from the account"
#     requirements:
#       - id: "two"
#         condition:
#           match: "all"
#           tests:
#             - fact: "authorized-signatures"
#               compare: "at-least"
#               to: {number: 2}
#         reason: "Withdrawing any money takes the signatures of two officers."
#       - id: "three"
#         condition:
#           match: "all"
#           tests:
#             - fact: "authorized-signatures"
#               compare: "at-least"
#               to: {number: 3}
#         unless:
#           match: "all"
#           tests: [{fact: "opening-an-account", is: false}]
#         reason: "Opening a new account takes the signatures of
#           three officers."
#     standard: "finances.fairgarden.org/policies/account-signatures"
package handbook.serenity.policies["using-the-account"]

import rego.v1

# METADATA
# title: "Using the garden’s account"
# description: >-
#   Money from the garden’s account may be withdrawn,
#   or a new account opened only if all of these are true:
#
#   (a) the number of officers who signed is at least 2;
#
#   (b) the number of officers who signed is at least 3,
#   unless it withdraws from the account.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "authorized-signatures"
#     - "opening-an-account"
#   standard: "finances.fairgarden.org/policies/account-signatures"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# authorized-signatures: the number of officers who signed; a number
# opening-an-account: whether it opens a new account; true or false
told_fact("authorized-signatures") := input.facts["authorized-signatures"] if {
	is_number(input.facts["authorized-signatures"])
}

told_fact("opening-an-account") := input.facts["opening-an-account"] if is_boolean(input.facts["opening-an-account"])

fact_pairs contains [id, value] if {
	some id in ["authorized-signatures", "opening-an-account"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["authorized-signatures", "opening-an-account"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of officers who signed is at least 2
met contains "two" if facts["authorized-signatures"] >= 2

# (b) the number of officers who signed is at least 3,
#     unless it withdraws from the account
met contains "three" if facts["authorized-signatures"] >= 3

# When (b) is not asked.
waived contains "three" if facts["opening-an-account"] == false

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
#     two: "Withdrawing any money takes the signatures of two officers."
#     three: "Opening a new account takes the signatures of three officers."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
