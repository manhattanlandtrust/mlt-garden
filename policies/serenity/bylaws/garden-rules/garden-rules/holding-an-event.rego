# METADATA
# title: "Holding an event"
# description: "Events are the whole garden’s, agreed together."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#holding-an-event"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "holding-an-event"
#     title: "Holding an event"
#     comments: "file://./comments.md#holding-an-event"
#     kind: "permission"
#     topic: "events"
#     subject: "An event or party, a fundraiser among them"
#     action: "be held"
#     facts:
#       - id: "joint-effort"
#         type: "yes-no"
#         label: "it is a joint effort of the members"
#         negative: "it is one member’s own"
#       - id: "event-endorsed"
#         type: "yes-no"
#         label: "the membership agreed to it by a majority vote"
#         negative: "the membership has not agreed"
#     requirements:
#       - id: "joint"
#         condition: {match: "all", tests: [{fact: "joint-effort", is: true}]}
#         reason: "It is a joint effort."
#       - id: "agreed"
#         condition: {match: "all", tests: [{fact: "event-endorsed", is: true}]}
#         reason: "The membership agrees to it by a majority vote."
#     standard: "events.fairgarden.org/policies/event-approval"
package handbook.serenity.policies["holding-an-event"]

import rego.v1

# METADATA
# title: "Holding an event"
# description: >-
#   An event or party, a fundraiser among them may be held only
#   if all of these are true:
#
#   (a) it is a joint effort of the members;
#
#   (b) the membership agreed to it by a majority vote.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "events"
#   facts:
#     - "joint-effort"
#     - "event-endorsed"
#   standard: "events.fairgarden.org/policies/event-approval"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# joint-effort: whether it is a joint effort of the members; true or false
# event-endorsed: whether the membership agreed to it by a majority vote;
# true or false
told_fact("joint-effort") := input.facts["joint-effort"] if is_boolean(input.facts["joint-effort"])

told_fact("event-endorsed") := input.facts["event-endorsed"] if is_boolean(input.facts["event-endorsed"])

fact_pairs contains [id, value] if {
	some id in ["joint-effort", "event-endorsed"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["joint-effort", "event-endorsed"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is a joint effort of the members
met contains "joint" if facts["joint-effort"] == true

# (b) the membership agreed to it by a majority vote
met contains "agreed" if facts["event-endorsed"] == true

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
#     joint: "It is a joint effort."
#     agreed: "The membership agrees to it by a majority vote."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
