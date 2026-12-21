# METADATA
# title: "Keeping the combination"
# description: "The garden is open to its members, and locked behind them."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#keeping-the-combination"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "keeping-the-combination"
#     title: "Keeping the combination"
#     comments: "file://./comments.md#keeping-the-combination"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A member"
#     verb: "is"
#     action: "keeping the garden locked as they should"
#     facts:
#       - id: "copied-or-handed-on"
#         type: "yes-no"
#         label: "they shared it with a non-member"
#         negative: "they kept it to members"
#       - id: "gate-locked"
#         type: "yes-no"
#         label: "they locked the gate"
#         negative: "they left it unlocked"
#       - id: "property-secured"
#         type: "yes-no"
#         label: "they locked the shed and compost doors"
#         negative: "they left them open"
#     requirements:
#       - id: "shared"
#         condition:
#           match: "all"
#           tests: [{fact: "copied-or-handed-on", is: false}]
#         reason: "The lock combination is never shared with non-members."
#       - id: "locked"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "gate-locked", is: true}
#             - {fact: "property-secured", is: true}
#         reason: "They lock the garden gate after leaving,
#           and the shed and compost doors."
#     standard: "operations.fairgarden.org/policies/key-care"
package handbook.carver.policies["keeping-the-combination"]

import rego.v1

# METADATA
# title: "Keeping the combination"
# description: >-
#   A member is keeping the garden locked as they should only
#   if all of these are true:
#
#   (a) they kept it to members;
#
#   (b) all of these are true:
#         (i) they locked the gate;
#         (ii) they locked the shed and compost doors.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "copied-or-handed-on"
#     - "gate-locked"
#     - "property-secured"
#   standard: "operations.fairgarden.org/policies/key-care"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# copied-or-handed-on: whether they shared it with a non-member; true or false
# gate-locked: whether they locked the gate; true or false
# property-secured: whether they locked the shed and compost doors;
# true or false
told_fact("copied-or-handed-on") := input.facts["copied-or-handed-on"] if is_boolean(input.facts["copied-or-handed-on"])

told_fact("gate-locked") := input.facts["gate-locked"] if is_boolean(input.facts["gate-locked"])

told_fact("property-secured") := input.facts["property-secured"] if is_boolean(input.facts["property-secured"])

fact_pairs contains [id, value] if {
	some id in ["copied-or-handed-on", "gate-locked", "property-secured"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["copied-or-handed-on", "gate-locked", "property-secured"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they kept it to members
met contains "shared" if facts["copied-or-handed-on"] == false

# (b) all of these are true:
#       (i) they locked the gate;
#       (ii) they locked the shed and compost doors
met contains "locked" if {
	facts["gate-locked"] == true
	facts["property-secured"] == true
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
#     shared: "The lock combination is never shared with non-members."
#     locked: "They lock the garden gate after leaving,
#       and the shed and compost doors."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
