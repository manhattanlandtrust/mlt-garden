# METADATA
# title: "Locking up, and opening to the public"
# description: >-
#   The garden is never left open, or open with nobody to look after it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#locking-up-and-opening-to-the-public"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "locking-up"
#     title: "Locking up, and opening to the public"
#     comments: "file://./comments.md#locking-up-and-opening-to-the-public"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A member"
#     verb: "is"
#     action: "looking after the gate as they should"
#     facts:
#       - id: "gate-locked"
#         type: "yes-no"
#         label: "they locked the gate when they left"
#         negative: "they left it unlocked"
#       - id: "present-while-open"
#         type: "yes-no"
#         label: "they are there whenever it is open to the public"
#         negative: "they left it open with nobody there"
#     requirements:
#       - id: "locked"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "gate-locked", is: true}
#             - {fact: "present-while-open", is: true}
#         reason: "Members lock the gate after leaving the garden,
#           and are present whenever it is open to the general public."
#     standard: "operations.fairgarden.org/policies/locking-up"
package handbook.serenity.policies["locking-up"]

import rego.v1

# METADATA
# title: "Locking up, and opening to the public"
# description: >-
#   A member is looking after the gate as they should only
#   if all of these are true:
#     (i) they locked the gate when they left;
#     (ii) they are there whenever it is open to the public.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "gate-locked"
#     - "present-while-open"
#   standard: "operations.fairgarden.org/policies/locking-up"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# gate-locked: whether they locked the gate when they left; true or false
# present-while-open: whether they are there whenever it is open to the public;
# true or false
told_fact("gate-locked") := input.facts["gate-locked"] if is_boolean(input.facts["gate-locked"])

told_fact("present-while-open") := input.facts["present-while-open"] if is_boolean(input.facts["present-while-open"])

fact_pairs contains [id, value] if {
	some id in ["gate-locked", "present-while-open"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["gate-locked", "present-while-open"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) they locked the gate when they left;
#       (ii) they are there whenever it is open to the public
met contains "locked" if {
	facts["gate-locked"] == true
	facts["present-while-open"] == true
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
#     locked: "Members lock the gate after leaving the garden,
#       and are present whenever it is open to the general public."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
