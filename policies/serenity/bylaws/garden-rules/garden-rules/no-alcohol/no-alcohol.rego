# METADATA
# title: "No alcohol"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#no-alcohol"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "no-alcohol"
#     title: "No alcohol"
#     comments: "file://./comments.md#no-alcohol"
#     kind: "permission"
#     topic: "conduct"
#     subject: "Something done in the garden"
#     verb: "is"
#     action: "allowed"
#     facts:
#       - id: "alcohol"
#         type: "yes-no"
#         label: "it involves alcoholic beverages"
#         negative: "it involves no alcoholic beverages"
#     requirements:
#       - id: "alcohol"
#         condition: {match: "all", tests: [{fact: "alcohol", is: false}]}
#         reason: "No alcoholic beverages are allowed in the garden."
package handbook.serenity.policies["no-alcohol"]

import rego.v1

# METADATA
# title: "No alcohol"
# description: >-
#   Something done in the garden is allowed only
#   if it involves no alcoholic beverages.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "alcohol"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# alcohol: whether it involves alcoholic beverages; true or false
told_fact("alcohol") := input.facts.alcohol if is_boolean(input.facts.alcohol)

fact_pairs contains ["alcohol", value] if value := told_fact("alcohol")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["alcohol"] if not "alcohol" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it involves no alcoholic beverages
met contains "alcohol" if facts.alcohol == false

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
#   reason_words: {alcohol: "No alcoholic beverages are allowed in the garden."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
