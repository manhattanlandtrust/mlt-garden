# METADATA
# title: "A number to call"
# description: "Anyone passing by can find out how to get involved."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-number-to-call"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-number-to-call"
#     title: "A number to call"
#     comments: "file://./comments.md#a-number-to-call"
#     kind: "permission"
#     topic: "membership"
#     subject: "The garden’s open hours sign"
#     verb: "is"
#     action: "as it should be"
#     facts:
#       - id: "contact-number-posted"
#         type: "yes-no"
#         label: "it has a contact number for the garden"
#         negative: "it has no contact number"
#     requirements:
#       - id: "contact-number-posted"
#         condition:
#           match: "all"
#           tests: [{fact: "contact-number-posted", is: true}]
#         reason: "There is a contact number for the garden on the posted open
#           hours sign."
package handbook.serenity.policies["a-number-to-call"]

import rego.v1

# METADATA
# title: "A number to call"
# description: >-
#   The garden’s open hours sign is as it should be only
#   if it has a contact number for the garden.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "contact-number-posted"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# contact-number-posted: whether it has a contact number for the garden;
# true or false
told_fact("contact-number-posted") := input.facts["contact-number-posted"] if {
	is_boolean(input.facts["contact-number-posted"])
}

fact_pairs contains ["contact-number-posted", value] if value := told_fact("contact-number-posted")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["contact-number-posted"] if not "contact-number-posted" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it has a contact number for the garden
met contains "contact-number-posted" if facts["contact-number-posted"] == true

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
#     "contact-number-posted": "There is a contact number for the garden on the
#       posted open hours sign."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
