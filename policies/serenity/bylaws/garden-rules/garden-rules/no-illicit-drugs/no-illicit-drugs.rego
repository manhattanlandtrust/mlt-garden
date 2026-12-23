# METADATA
# title: "No illicit drugs"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#no-illicit-drugs"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "no-illicit-drugs"
#     title: "No illicit drugs"
#     comments: "file://./comments.md#no-illicit-drugs"
#     kind: "permission"
#     topic: "conduct"
#     subject: "Something done in the garden"
#     verb: "is"
#     action: "allowed"
#     facts:
#       - id: "illicit-drugs"
#         type: "yes-no"
#         label: "it involves illicit drug use"
#         negative: "it involves no illicit drugs"
#     requirements:
#       - id: "illicit-drugs"
#         condition: {match: "all", tests: [{fact: "illicit-drugs", is: false}]}
#         reason: "Illicit drug use is prohibited in the garden."
package handbook.serenity.policies["no-illicit-drugs"]

import rego.v1

# METADATA
# title: "No illicit drugs"
# description: >-
#   Something done in the garden is allowed only
#   if it involves no illicit drugs.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "illicit-drugs"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# illicit-drugs: whether it involves illicit drug use; true or false
told_fact("illicit-drugs") := input.facts["illicit-drugs"] if is_boolean(input.facts["illicit-drugs"])

fact_pairs contains ["illicit-drugs", value] if value := told_fact("illicit-drugs")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["illicit-drugs"] if not "illicit-drugs" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it involves no illicit drugs
met contains "illicit-drugs" if facts["illicit-drugs"] == false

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
#     "illicit-drugs": "Illicit drug use is prohibited in the garden."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
