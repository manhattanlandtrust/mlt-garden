# METADATA
# title: "No political activity"
# description: >-
#   The garden is a nonpartisan, apolitical space, the same for every party,
#   candidate and cause.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#no-political-activity"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "no-political-activity"
#     title: "No political activity"
#     comments: "file://./comments.md#no-political-activity"
#     kind: "permission"
#     topic: "conduct"
#     subject: "Something done in the garden, or at a garden-sponsored event"
#     verb: "is"
#     action: "allowed"
#     facts:
#       - id: "for-or-against-a-candidate"
#         type: "yes-no"
#         label: "it campaigns for or against a candidate"
#         negative: "it campaigns for nobody"
#       - id: "political-activity"
#         type: "yes-no"
#         label: "it displays political signage or materials,
#           or is organized political activity"
#         negative: "it is nothing political"
#     requirements:
#       - id: "apolitical"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "for-or-against-a-candidate", is: false}
#             - {fact: "political-activity", is: false}
#         reason: "No political campaigning, no political signage or materials,
#           and no organized political activity of any kind."
#     standard: "www.fairgarden.org/policies/political-activity"
package handbook.carver.policies["no-political-activity"]

import rego.v1

# METADATA
# title: "No political activity"
# description: >-
#   Something done in the garden, or at a garden-sponsored event is allowed only
#   if all of these are true:
#     (i) it campaigns for nobody;
#     (ii) it is nothing political.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "for-or-against-a-candidate"
#     - "political-activity"
#   standard: "www.fairgarden.org/policies/political-activity"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# for-or-against-a-candidate: whether it campaigns for or against a candidate;
# true or false
# political-activity: whether it displays political signage or materials,
# or is organized political activity; true or false
told_fact("for-or-against-a-candidate") := input.facts["for-or-against-a-candidate"] if {
	is_boolean(input.facts["for-or-against-a-candidate"])
}

told_fact("political-activity") := input.facts["political-activity"] if is_boolean(input.facts["political-activity"])

fact_pairs contains [id, value] if {
	some id in ["for-or-against-a-candidate", "political-activity"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["for-or-against-a-candidate", "political-activity"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) it campaigns for nobody;
#       (ii) it is nothing political
met contains "apolitical" if {
	facts["for-or-against-a-candidate"] == false
	facts["political-activity"] == false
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
#     apolitical: "No political campaigning, no political signage or materials,
#       and no organized political activity of any kind."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
