# METADATA
# title: "Calling a special meeting"
# description: >-
#   Members can be heard on something that cannot wait,
#   when the officers agree it needs a meeting.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#calling-a-special-meeting"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "calling-a-special-meeting"
#     title: "Calling a special meeting"
#     comments: "file://./comments.md#calling-a-special-meeting"
#     kind: "permission"
#     topic: "meetings"
#     subject: "A special meeting"
#     action: "be called"
#     facts:
#       - id: "officer-calling"
#         type: "yes-no"
#         label: "an officer brought a member’s request to the
#           executive committee"
#         negative: "no officer brought it"
#       - id: "officers-agree"
#         type: "yes-no"
#         label: "the officers agreed to call it"
#         negative: "the officers did not agree"
#     requirements:
#       - id: "asked"
#         condition:
#           match: "all"
#           tests: [{fact: "officer-calling", is: true}]
#         reason: "A member asks an officer, who brings the request to the
#           garden executive committee."
#       - id: "agreed"
#         condition: {match: "all", tests: [{fact: "officers-agree", is: true}]}
#         reason: "The garden officers reach an agreement to call it."
#     standard: "meetings.fairgarden.org/policies/special-meetings"
package handbook.serenity.policies["calling-a-special-meeting"]

import rego.v1

# METADATA
# title: "Calling a special meeting"
# description: >-
#   A special meeting may be called only if all of these are true:
#
#   (a) an officer brought a member’s request to the executive committee;
#
#   (b) the officers agreed to call it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "officer-calling"
#     - "officers-agree"
#   standard: "meetings.fairgarden.org/policies/special-meetings"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# officer-calling: whether an officer brought a member’s request to the
# executive committee; true or false
# officers-agree: whether the officers agreed to call it; true or false
told_fact("officer-calling") := input.facts["officer-calling"] if is_boolean(input.facts["officer-calling"])

told_fact("officers-agree") := input.facts["officers-agree"] if is_boolean(input.facts["officers-agree"])

fact_pairs contains [id, value] if {
	some id in ["officer-calling", "officers-agree"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["officer-calling", "officers-agree"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) an officer brought a member’s request to the executive committee
met contains "asked" if facts["officer-calling"] == true

# (b) the officers agreed to call it
met contains "agreed" if facts["officers-agree"] == true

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
#     asked: "A member asks an officer, who brings the request to the garden
#       executive committee."
#     agreed: "The garden officers reach an agreement to call it."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
