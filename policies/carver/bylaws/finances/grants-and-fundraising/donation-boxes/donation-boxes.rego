# METADATA
# title: "Donation boxes"
# description: "A donation box is safe, and watched."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#donation-boxes"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "donation-boxes"
#     title: "Donation boxes"
#     comments: "file://./comments.md#donation-boxes"
#     kind: "permission"
#     topic: "money"
#     subject: "A donation box"
#     action: "be used"
#     facts:
#       - id: "labeled"
#         type: "yes-no"
#         label: "it is labeled for MLT, for the garden"
#         negative: "it is not"
#       - id: "lockable"
#         type: "yes-no"
#         label: "it is kept locked, its keys with authorized officers"
#         negative: "it is not"
#       - id: "portable"
#         type: "yes-no"
#         label: "it is a portable box, at an event"
#         negative: "it stays where it is kept"
#       - id: "box-approved"
#         type: "yes-no"
#         label: "the Treasurer approved it first"
#         negative: "nobody approved it"
#       - id: "supervised"
#         type: "yes-no"
#         label: "someone supervises it at all times"
#         negative: "it is left alone"
#     requirements:
#       - id: "labeled"
#         condition:
#           match: "all"
#           tests: [{fact: "labeled", is: true}, {fact: "lockable", is: true}]
#         reason: "It is labeled “The Manhattan Land Trust for the benefit of
#           Carver Community Garden,” kept locked,
#           its keys held only by authorized officers."
#       - id: "portable"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "box-approved", is: true}
#             - {fact: "supervised", is: true}
#         unless: {match: "all", tests: [{fact: "portable", is: false}]}
#         reason: "A portable box at an event has the Treasurer’s approval
#           first, and is supervised at all times;
#           suspected theft or misuse is reported to the MLT Treasurer within
#           ten (10) days."
#     standard: "donations.fairgarden.org/policies/donation-boxes"
#     covers: "garden-donation-boxes"
package handbook.carver.policies["donation-boxes"]

import rego.v1

# METADATA
# title: "Donation boxes"
# description: >-
#   A donation box may be used only if all of these are true:
#
#   (a) all of these are true:
#         (i) it is labeled for MLT, for the garden;
#         (ii) it is kept locked, its keys with authorized officers;
#   (b) all of these are true:
#         (i) the Treasurer approved it first;
#         (ii) someone supervises it at all times;
#       unless it stays where it is kept.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "labeled"
#     - "lockable"
#     - "portable"
#     - "box-approved"
#     - "supervised"
#   standard: "donations.fairgarden.org/policies/donation-boxes"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# labeled: whether it is labeled for MLT, for the garden; true or false
# lockable: whether it is kept locked, its keys with authorized officers;
# true or false
# portable: whether it is a portable box, at an event; true or false
# box-approved: whether the Treasurer approved it first; true or false
# supervised: whether someone supervises it at all times; true or false
told_fact("labeled") := input.facts.labeled if is_boolean(input.facts.labeled)

told_fact("lockable") := input.facts.lockable if is_boolean(input.facts.lockable)

told_fact("portable") := input.facts.portable if is_boolean(input.facts.portable)

told_fact("box-approved") := input.facts["box-approved"] if is_boolean(input.facts["box-approved"])

told_fact("supervised") := input.facts.supervised if is_boolean(input.facts.supervised)

fact_pairs contains [id, value] if {
	some id in ["labeled", "lockable", "portable", "box-approved", "supervised"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["labeled", "lockable", "portable", "box-approved", "supervised"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) it is labeled for MLT, for the garden;
#       (ii) it is kept locked, its keys with authorized officers
met contains "labeled" if {
	facts.labeled == true
	facts.lockable == true
}

# (b) all of these are true:
#       (i) the Treasurer approved it first;
#       (ii) someone supervises it at all times;
#     unless it stays where it is kept
met contains "portable" if {
	facts["box-approved"] == true
	facts.supervised == true
}

# When (b) is not asked.
waived contains "portable" if facts.portable == false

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
#     labeled: "It is labeled “The Manhattan Land Trust for the benefit of
#       Carver Community Garden,” kept locked, its keys held only by
#       authorized officers."
#     portable: "A portable box at an event has the Treasurer’s approval first,
#       and is supervised at all times; suspected theft
#       or misuse is reported to the MLT Treasurer within ten (10) days."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
