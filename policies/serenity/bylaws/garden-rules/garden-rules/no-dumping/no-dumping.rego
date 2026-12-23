# METADATA
# title: "No dumping"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#no-dumping"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "no-dumping"
#     title: "No dumping"
#     comments: "file://./comments.md#no-dumping"
#     kind: "permission"
#     topic: "conduct"
#     subject: "Something done in the garden"
#     verb: "is"
#     action: "allowed"
#     facts:
#       - id: "litter"
#         type: "yes-no"
#         label: "it dumps trash or garbage"
#         negative: "it leaves no trash"
#     requirements:
#       - id: "litter"
#         condition: {match: "all", tests: [{fact: "litter", is: false}]}
#         reason: "No dumping of trash and garbage in the garden."
package handbook.serenity.policies["no-dumping"]

import rego.v1

# METADATA
# title: "No dumping"
# description: >-
#   Something done in the garden is allowed only if it leaves no trash.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "litter"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# litter: whether it dumps trash or garbage; true or false
told_fact("litter") := input.facts.litter if is_boolean(input.facts.litter)

fact_pairs contains ["litter", value] if value := told_fact("litter")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["litter"] if not "litter" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it leaves no trash
met contains "litter" if facts.litter == false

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
#   reason_words: {litter: "No dumping of trash and garbage in the garden."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
