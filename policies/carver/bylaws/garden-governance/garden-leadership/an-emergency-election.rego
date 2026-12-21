# METADATA
# title: "An emergency election"
# description: >-
#   An office left empty, or held by someone not elected, is filled at once.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#an-emergency-election"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "an-emergency-election"
#     title: "An emergency election"
#     comments: "file://./comments.md#an-emergency-election"
#     kind: "permission"
#     topic: "officers"
#     subject: "An emergency election"
#     action: "be held"
#     facts:
#       - id: "office-empty"
#         type: "yes-no"
#         label: "an office is empty, or held by someone not voted in"
#         negative: "every office is held"
#       - id: "elected-at-next-meeting"
#         type: "yes-no"
#         label: "it is at the next membership meeting"
#         negative: "it is not"
#     requirements:
#       - id: "vacancy"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "office-empty", is: true}
#             - {fact: "elected-at-next-meeting", is: true}
#         reason: "At the next membership meeting,
#           when an officer is no longer in good standing,
#           has not been officially voted in, or steps down."
#     standard: "membership.fairgarden.org/policies/vacancy-elections"
package handbook.carver.policies["an-emergency-election"]

import rego.v1

# METADATA
# title: "An emergency election"
# description: >-
#   An emergency election may be held only if all of these are true:
#     (i) an office is empty, or held by someone not voted in;
#     (ii) it is at the next membership meeting.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "office-empty"
#     - "elected-at-next-meeting"
#   standard: "membership.fairgarden.org/policies/vacancy-elections"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# office-empty: whether an office is empty, or held by someone not voted in;
# true or false
# elected-at-next-meeting: whether it is at the next membership meeting;
# true or false
told_fact("office-empty") := input.facts["office-empty"] if is_boolean(input.facts["office-empty"])

told_fact("elected-at-next-meeting") := input.facts["elected-at-next-meeting"] if {
	is_boolean(input.facts["elected-at-next-meeting"])
}

fact_pairs contains [id, value] if {
	some id in ["office-empty", "elected-at-next-meeting"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["office-empty", "elected-at-next-meeting"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) an office is empty, or held by someone not voted in;
#       (ii) it is at the next membership meeting
met contains "vacancy" if {
	facts["office-empty"] == true
	facts["elected-at-next-meeting"] == true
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
#     vacancy: "At the next membership meeting, when an officer is no longer in
#       good standing, has not been officially voted in, or steps down."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
