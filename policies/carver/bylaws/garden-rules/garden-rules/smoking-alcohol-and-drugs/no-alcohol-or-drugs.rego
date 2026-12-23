# METADATA
# title: "No alcohol or drugs"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#no-alcohol-or-drugs"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "no-alcohol-or-drugs"
#     title: "No alcohol or drugs"
#     comments: "file://./comments.md#no-alcohol-or-drugs"
#     kind: "permission"
#     topic: "conduct"
#     subject: "Something done in the garden"
#     verb: "is"
#     action: "allowed"
#     facts:
#       - id: "alcohol"
#         type: "yes-no"
#         label: "it involves alcohol"
#         negative: "it involves no alcohol"
#       - id: "illicit-drugs"
#         type: "yes-no"
#         label: "it involves drugs, or growing an illegal substance"
#         negative: "it involves no drugs and no illegal plant"
#     requirements:
#       - id: "alcohol"
#         condition: {match: "all", tests: [{fact: "alcohol", is: false}]}
#         reason: "Use of alcohol is prohibited,
#           and is grounds for suspension for two weeks."
#       - id: "illicit-drugs"
#         condition: {match: "all", tests: [{fact: "illicit-drugs", is: false}]}
#         reason: "Use of drugs, and growing any illegal substance,
#           is prohibited, and is grounds for suspension for two weeks."
package handbook.carver.policies["no-alcohol-or-drugs"]

import rego.v1

# METADATA
# title: "No alcohol or drugs"
# description: >-
#   Something done in the garden is allowed only if all of these are true:
#
#   (a) it involves no alcohol;
#
#   (b) it involves no drugs and no illegal plant.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "alcohol"
#     - "illicit-drugs"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# alcohol: whether it involves alcohol; true or false
# illicit-drugs: whether it involves drugs, or growing an illegal substance;
# true or false
told_fact("alcohol") := input.facts.alcohol if is_boolean(input.facts.alcohol)

told_fact("illicit-drugs") := input.facts["illicit-drugs"] if is_boolean(input.facts["illicit-drugs"])

fact_pairs contains [id, value] if {
	some id in ["alcohol", "illicit-drugs"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["alcohol", "illicit-drugs"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it involves no alcohol
met contains "alcohol" if facts.alcohol == false

# (b) it involves no drugs and no illegal plant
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
#     alcohol: "Use of alcohol is prohibited, and is grounds for suspension for
#       two weeks."
#     "illicit-drugs": "Use of drugs, and growing any illegal substance,
#       is prohibited, and is grounds for suspension for two weeks."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
