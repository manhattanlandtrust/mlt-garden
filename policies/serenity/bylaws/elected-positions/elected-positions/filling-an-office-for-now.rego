# METADATA
# title: "Filling an office for now"
# description: >-
#   An office left empty is filled until the next term,
#   by election if more than one wants it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#filling-an-office-for-now"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "filling-an-office-for-now"
#     title: "Filling an office for now"
#     comments: "file://./comments.md#filling-an-office-for-now"
#     kind: "permission"
#     topic: "officers"
#     subject: "Someone"
#     action: "fill an empty office until the next term"
#     facts:
#       - id: "contested"
#         type: "yes-no"
#         label: "more than one is interested in filling it"
#         negative: "only one offered"
#       - id: "elected"
#         type: "yes-no"
#         label: "they won the election for it"
#         negative: "they were not elected"
#     requirements:
#       - id: "elected"
#         condition: {match: "all", tests: [{fact: "elected", is: true}]}
#         unless: {match: "all", tests: [{fact: "contested", is: false}]}
#         reason: "The Garden Members find a temporary volunteer to fill it;
#           if more than one is interested, there is an election."
#     standard: "membership.fairgarden.org/policies/interim-officers"
package handbook.serenity.policies["filling-an-office-for-now"]

import rego.v1

# METADATA
# title: "Filling an office for now"
# description: >-
#   Someone may fill an empty office until the next term only
#   if they won the election for it, unless only one offered.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "contested"
#     - "elected"
#   standard: "membership.fairgarden.org/policies/interim-officers"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# contested: whether more than one is interested in filling it; true or false
# elected: whether they won the election for it; true or false
told_fact("contested") := input.facts.contested if is_boolean(input.facts.contested)

told_fact("elected") := input.facts.elected if is_boolean(input.facts.elected)

fact_pairs contains [id, value] if {
	some id in ["contested", "elected"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["contested", "elected"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they won the election for it, unless only one offered
met contains "elected" if facts.elected == true

# When (a) is not asked.
waived contains "elected" if facts.contested == false

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
	not id in waived
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     elected: "The Garden Members find a temporary volunteer to fill it;
#       if more than one is interested, there is an election."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
