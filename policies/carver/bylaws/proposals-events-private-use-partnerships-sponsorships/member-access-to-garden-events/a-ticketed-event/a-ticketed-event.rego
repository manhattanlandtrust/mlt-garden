# METADATA
# title: "A ticketed event"
# description: >-
#   Members know what an outside organization charges in the garden,
#   and where it goes.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-ticketed-event"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-ticketed-event"
#     title: "A ticketed event"
#     comments: "file://./comments.md#a-ticketed-event"
#     kind: "permission"
#     topic: "events"
#     subject: "The proposal for a ticketed event with an outside organization"
#     verb: "is"
#     action: "complete"
#     facts:
#       - id: "discloses-the-price"
#         type: "yes-no"
#         label: "it discloses the public ticket price"
#         negative: "it does not"
#       - id: "discloses-members-access"
#         type: "yes-no"
#         label: "it discloses the access or discount members get"
#         negative: "it does not"
#       - id: "discloses-the-proceeds"
#         type: "yes-no"
#         label: "it discloses how the proceeds are used or distributed"
#         negative: "it does not"
#     requirements:
#       - id: "discloses-the-price"
#         condition:
#           match: "all"
#           tests: [{fact: "discloses-the-price", is: true}]
#         reason: "It discloses the public ticket price."
#       - id: "discloses-members-access"
#         condition:
#           match: "all"
#           tests: [{fact: "discloses-members-access", is: true}]
#         reason: "It discloses the access or discount provided to
#           Garden members."
#       - id: "discloses-the-proceeds"
#         condition:
#           match: "all"
#           tests: [{fact: "discloses-the-proceeds", is: true}]
#         reason: "It discloses how event proceeds will be used or distributed."
package handbook.carver.policies["a-ticketed-event"]

import rego.v1

# METADATA
# title: "A ticketed event"
# description: >-
#   The proposal for a ticketed event with an outside organization is complete
#   only if all of these are true:
#
#   (a) it discloses the public ticket price;
#
#   (b) it discloses the access or discount members get;
#
#   (c) it discloses how the proceeds are used or distributed.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "events"
#   facts:
#     - "discloses-the-price"
#     - "discloses-members-access"
#     - "discloses-the-proceeds"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# discloses-the-price: whether it discloses the public ticket price;
# true or false
# discloses-members-access: whether it discloses the access
# or discount members get; true or false
# discloses-the-proceeds: whether it discloses how the proceeds are used
# or distributed; true or false
told_fact("discloses-the-price") := input.facts["discloses-the-price"] if is_boolean(input.facts["discloses-the-price"])

told_fact("discloses-members-access") := input.facts["discloses-members-access"] if {
	is_boolean(input.facts["discloses-members-access"])
}

told_fact("discloses-the-proceeds") := input.facts["discloses-the-proceeds"] if {
	is_boolean(input.facts["discloses-the-proceeds"])
}

fact_pairs contains [id, value] if {
	some id in ["discloses-the-price", "discloses-members-access", "discloses-the-proceeds"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["discloses-the-price", "discloses-members-access", "discloses-the-proceeds"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it discloses the public ticket price
met contains "discloses-the-price" if facts["discloses-the-price"] == true

# (b) it discloses the access or discount members get
met contains "discloses-members-access" if facts["discloses-members-access"] == true

# (c) it discloses how the proceeds are used or distributed
met contains "discloses-the-proceeds" if facts["discloses-the-proceeds"] == true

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
#     "discloses-the-price": "It discloses the public ticket price."
#     "discloses-members-access": "It discloses the access
#       or discount provided to Garden members."
#     "discloses-the-proceeds": "It discloses how event proceeds will be used
#       or distributed."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
