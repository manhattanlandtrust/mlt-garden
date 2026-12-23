# METADATA
# title: "Changing an approved proposal"
# description: "What was approved is what happens."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#changing-an-approved-proposal"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "changing-an-approved-proposal"
#     title: "Changing an approved proposal"
#     comments: "file://./comments.md#changing-an-approved-proposal"
#     kind: "permission"
#     topic: "events"
#     subject: "A significant change to an approved proposal"
#     action: "go ahead"
#     facts:
#       - id: "executive-told"
#         type: "yes-no"
#         label: "the Executive Committee was told"
#         negative: "it was not told"
#       - id: "change-approved"
#         type: "yes-no"
#         label: "the Executive Committee approves it"
#         negative: "it does not"
#     requirements:
#       - id: "told"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "executive-told", is: true}
#             - {fact: "change-approved", is: true}
#         reason: "A change to its date, scope, attendance, partners,
#           vendors or amplified sound is told to the Executive Committee,
#           and may need its approval again."
#     standard: "events.fairgarden.org/policies/proposal-changes"
package handbook.carver.policies["changing-an-approved-proposal"]

import rego.v1

# METADATA
# title: "Changing an approved proposal"
# description: >-
#   A significant change to an approved proposal may go ahead only
#   if all of these are true:
#     (i) the Executive Committee was told;
#     (ii) the Executive Committee approves it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "events"
#   facts:
#     - "executive-told"
#     - "change-approved"
#   standard: "events.fairgarden.org/policies/proposal-changes"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# executive-told: whether the Executive Committee was told; true or false
# change-approved: whether the Executive Committee approves it; true or false
told_fact("executive-told") := input.facts["executive-told"] if is_boolean(input.facts["executive-told"])

told_fact("change-approved") := input.facts["change-approved"] if is_boolean(input.facts["change-approved"])

fact_pairs contains [id, value] if {
	some id in ["executive-told", "change-approved"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["executive-told", "change-approved"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) the Executive Committee was told;
#       (ii) the Executive Committee approves it
met contains "told" if {
	facts["executive-told"] == true
	facts["change-approved"] == true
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
#     told: "A change to its date, scope, attendance, partners,
#       vendors or amplified sound is told to the Executive Committee,
#       and may need its approval again."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
