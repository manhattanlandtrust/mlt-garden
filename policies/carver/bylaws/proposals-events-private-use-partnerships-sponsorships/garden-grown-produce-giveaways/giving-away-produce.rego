# METADATA
# title: "Giving away produce"
# description: >-
#   What the garden grows is shared, and what belongs to everyone
#   stays everyone’s.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#giving-away-produce"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "giving-away-produce"
#     title: "Giving away produce"
#     comments: "file://./comments.md#giving-away-produce"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Produce from a community-managed plot"
#     action: "be given away"
#     facts:
#       - id: "produce-items"
#         type: "number"
#         label: "the items given away"
#       - id: "members-voted"
#         type: "yes-no"
#         label: "the membership, or the Executive Committee for perishables,
#           approved it"
#         negative: "nobody approved it"
#       - id: "reserved"
#         type: "yes-no"
#         label: "it is reserved for an approved purpose"
#         negative: "it is not reserved"
#       - id: "grown-here"
#         type: "yes-no"
#         label: "it was grown in the garden"
#         negative: "it came from outside"
#     requirements:
#       - id: "small"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "produce-items", compare: "at-most", to: {number: 5}}
#             - {fact: "members-voted", is: true}
#         reason: "A member may give away a small amount,
#           no more than five items or a small household quantity, when ripe;
#           anything planned or substantial is approved by the membership as a
#           garden community giveaway, or by the Executive Committee
#           when waiting would waste it, and reported."
#       - id: "not-reserved"
#         condition: {match: "all", tests: [{fact: "reserved", is: false}]}
#         reason: "Not produce reserved for an approved event, giveaway,
#           program or other purpose."
#       - id: "grown-here"
#         condition: {match: "all", tests: [{fact: "grown-here", is: true}]}
#         reason: "Only food grown in the garden:
#           no outside groceries, pantry items, or prepared or packaged food."
#     standard: "operations.fairgarden.org/policies/produce"
package handbook.carver.policies["giving-away-produce"]

import rego.v1

# METADATA
# title: "Giving away produce"
# description: "Produce from a community-managed plot may be given away only
#   if all of these are true:\n(a) at least one of these is true:\n      (i) the
#   items given away is at most 5;\n      (ii) the membership,
#   or the Executive Committee for perishables, approved it;\n(b) it is not
#   reserved;\n(c) it was grown in the garden."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "produce-items"
#     - "members-voted"
#     - "reserved"
#     - "grown-here"
#   standard: "operations.fairgarden.org/policies/produce"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# produce-items: the items given away; a number
# members-voted: whether the membership, or the Executive Committee for
# perishables, approved it; true or false
# reserved: whether it is reserved for an approved purpose; true or false
# grown-here: whether it was grown in the garden; true or false
told_fact("produce-items") := input.facts["produce-items"] if is_number(input.facts["produce-items"])

told_fact("members-voted") := input.facts["members-voted"] if is_boolean(input.facts["members-voted"])

told_fact("reserved") := input.facts.reserved if is_boolean(input.facts.reserved)

told_fact("grown-here") := input.facts["grown-here"] if is_boolean(input.facts["grown-here"])

fact_pairs contains [id, value] if {
	some id in ["produce-items", "members-voted", "reserved", "grown-here"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["produce-items", "members-voted", "reserved", "grown-here"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) the items given away is at most 5;
#       (ii) the membership, or the Executive Committee for perishables,
#            approved it
met contains "small" if facts["produce-items"] <= 5

met contains "small" if facts["members-voted"] == true

# (b) it is not reserved
met contains "not-reserved" if facts.reserved == false

# (c) it was grown in the garden
met contains "grown-here" if facts["grown-here"] == true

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
#     small: "A member may give away a small amount,
#       no more than five items or a small household quantity, when ripe;
#       anything planned or substantial is approved by the membership as a
#       garden community giveaway, or by the Executive Committee
#       when waiting would waste it, and reported."
#     "not-reserved": "Not produce reserved for an approved event, giveaway,
#       program or other purpose."
#     "grown-here": "Only food grown in the garden:
#       no outside groceries, pantry items, or prepared or packaged food."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
