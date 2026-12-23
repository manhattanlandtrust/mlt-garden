# METADATA
# title: "Donation checks"
# description: "Every donation reaches the garden, through its sponsor."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#donation-checks"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "donation-checks"
#     title: "Donation checks"
#     comments: "file://./comments.md#donation-checks"
#     kind: "permission"
#     topic: "money"
#     subject: "A donation"
#     verb: "is"
#     action: "given as it should be"
#     facts:
#       - id: "payable-to-sponsor"
#         type: "yes-no"
#         label: "it is payable to The Manhattan Land Trust"
#         negative: "it is payable to someone else"
#       - id: "notes-the-member"
#         type: "yes-no"
#         label: "it is noted as being for Carver Community Garden"
#         negative: "it does not say so"
#     requirements:
#       - id: "payable"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "payable-to-sponsor", is: true}
#             - {fact: "notes-the-member", is: true}
#         reason: "Donation checks are made payable to “The Manhattan Land
#           Trust,” noted as being for Carver Community Garden;
#           cash donations are deposited into MLT’s designated account within
#           thirty (30) days."
#     standard: "donations.fairgarden.org/policies/checks"
package handbook.carver.policies["donation-checks"]

import rego.v1

# METADATA
# title: "Donation checks"
# description: >-
#   A donation is given as it should be only if all of these are true:
#     (i) it is payable to The Manhattan Land Trust;
#     (ii) it is noted as being for Carver Community Garden.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "payable-to-sponsor"
#     - "notes-the-member"
#   standard: "donations.fairgarden.org/policies/checks"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# payable-to-sponsor: whether it is payable to The Manhattan Land Trust;
# true or false
# notes-the-member: whether it is noted as being for Carver Community Garden;
# true or false
told_fact("payable-to-sponsor") := input.facts["payable-to-sponsor"] if is_boolean(input.facts["payable-to-sponsor"])

told_fact("notes-the-member") := input.facts["notes-the-member"] if is_boolean(input.facts["notes-the-member"])

fact_pairs contains [id, value] if {
	some id in ["payable-to-sponsor", "notes-the-member"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["payable-to-sponsor", "notes-the-member"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) it is payable to The Manhattan Land Trust;
#       (ii) it is noted as being for Carver Community Garden
met contains "payable" if {
	facts["payable-to-sponsor"] == true
	facts["notes-the-member"] == true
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
#     payable: "Donation checks are made payable to “The Manhattan Land Trust,”
#       noted as being for Carver Community Garden;
#       cash donations are deposited into MLT’s designated account within thirty
#       (30) days."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
