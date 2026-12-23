# METADATA
# title: "No gambling"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#no-gambling"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "no-gambling"
#     title: "No gambling"
#     comments: "file://./comments.md#no-gambling"
#     kind: "permission"
#     topic: "conduct"
#     subject: "Something done in the garden"
#     verb: "is"
#     action: "allowed"
#     facts:
#       - id: "gambling"
#         type: "yes-no"
#         label: "it is gambling"
#         negative: "it is not gambling"
#     requirements:
#       - id: "gambling"
#         condition: {match: "all", tests: [{fact: "gambling", is: false}]}
#         reason: "No gambling in the garden."
package handbook.serenity.policies["no-gambling"]

import rego.v1

# METADATA
# title: "No gambling"
# description: >-
#   Something done in the garden is allowed only if it is not gambling.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "gambling"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# gambling: whether it is gambling; true or false
told_fact("gambling") := input.facts.gambling if is_boolean(input.facts.gambling)

fact_pairs contains ["gambling", value] if value := told_fact("gambling")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["gambling"] if not "gambling" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is not gambling
met contains "gambling" if facts.gambling == false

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
#   reason_words: {gambling: "No gambling in the garden."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
