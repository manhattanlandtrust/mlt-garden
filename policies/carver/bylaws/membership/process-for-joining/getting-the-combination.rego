# METADATA
# title: "Getting the lock combination"
# description: >-
#   Only members who have done what membership takes can open the garden.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#getting-the-lock-combination"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "getting-the-combination"
#     title: "Getting the lock combination"
#     comments: "file://./comments.md#getting-the-lock-combination"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Someone"
#     action: "receive the lock combination"
#     facts:
#       - id: "requirements-completed"
#         type: "yes-no"
#         label: "they completed every membership requirement"
#         negative: "they have not"
#       - id: "fee-paid"
#         type: "yes-no"
#         label: "their membership fees were received"
#         negative: "they have not been received"
#     requirements:
#       - id: "requirements"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "requirements-completed", is: true}
#             - {fact: "fee-paid", is: true}
#         reason: "Not until the membership requirements are completed,
#           and the membership fees received; the combination changes each
#           season, and goes only to active members in good standing."
#     standard: "operations.fairgarden.org/policies/key-holding"
package handbook.carver.policies["getting-the-combination"]

import rego.v1

# METADATA
# title: "Getting the lock combination"
# description: >-
#   Someone may receive the lock combination only if all of these are true:
#     (i) they completed every membership requirement;
#     (ii) their membership fees were received.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "requirements-completed"
#     - "fee-paid"
#   standard: "operations.fairgarden.org/policies/key-holding"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# requirements-completed: whether they completed every membership requirement;
# true or false
# fee-paid: whether their membership fees were received; true or false
told_fact("requirements-completed") := input.facts["requirements-completed"] if {
	is_boolean(input.facts["requirements-completed"])
}

told_fact("fee-paid") := input.facts["fee-paid"] if is_boolean(input.facts["fee-paid"])

fact_pairs contains [id, value] if {
	some id in ["requirements-completed", "fee-paid"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["requirements-completed", "fee-paid"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) they completed every membership requirement;
#       (ii) their membership fees were received
met contains "requirements" if {
	facts["requirements-completed"] == true
	facts["fee-paid"] == true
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
#     requirements: "Not until the membership requirements are completed,
#       and the membership fees received; the combination changes each season,
#       and goes only to active members in good standing."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
