# METADATA
# title: "No stealing"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#no-stealing"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "no-stealing"
#     title: "No stealing"
#     comments: "file://./comments.md#no-stealing"
#     kind: "permission"
#     topic: "conduct"
#     subject: "Something done in the garden"
#     verb: "is"
#     action: "allowed"
#     facts:
#       - id: "stealing"
#         type: "yes-no"
#         label: "it takes garden tools, vegetables or plants
#           that are not theirs"
#         negative: "it takes nothing that is not theirs"
#     requirements:
#       - id: "stealing"
#         condition: {match: "all", tests: [{fact: "stealing", is: false}]}
#         reason: "Stealing is prohibited, including the removal of garden
#           tools, and of vegetables or plants from another garden
#           member’s area."
package handbook.serenity.policies["no-stealing"]

import rego.v1

# METADATA
# title: "No stealing"
# description: >-
#   Something done in the garden is allowed only if it takes nothing
#   that is not theirs.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "stealing"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# stealing: whether it takes garden tools, vegetables or plants
# that are not theirs; true or false
told_fact("stealing") := input.facts.stealing if is_boolean(input.facts.stealing)

fact_pairs contains ["stealing", value] if value := told_fact("stealing")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["stealing"] if not "stealing" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it takes nothing that is not theirs
met contains "stealing" if facts.stealing == false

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
#     stealing: "Stealing is prohibited, including the removal of garden tools,
#       and of vegetables or plants from another garden member’s area."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
