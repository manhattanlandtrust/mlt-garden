# METADATA
# title: "Approving a proposal"
# description: >-
#   The members hear of every proposal, and the Executive Committee decides.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#approving-a-proposal"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "approving-a-proposal"
#     title: "Approving a proposal"
#     comments: "file://./comments.md#approving-a-proposal"
#     kind: "permission"
#     topic: "events"
#     subject: "A proposal"
#     action: "be approved"
#     facts:
#       - id: "discussed-at-meeting"
#         type: "yes-no"
#         label: "it was presented at a general member meeting"
#         negative: "it was not"
#       - id: "event-endorsed"
#         type: "yes-no"
#         label: "the Executive Committee voted to approve it"
#         negative: "it has not"
#     requirements:
#       - id: "discussed"
#         condition:
#           match: "all"
#           tests: [{fact: "discussed-at-meeting", is: true}]
#         reason: "It is presented or discussed at a general member meeting,
#           so members know of it and can ask questions;
#           that discussion is not approval, and needs no vote of
#           the membership."
#       - id: "voted"
#         condition: {match: "all", tests: [{fact: "event-endorsed", is: true}]}
#         reason: "The Executive Committee votes to approve it."
#     standard: "events.fairgarden.org/policies/event-approval"
package handbook.carver.policies["approving-a-proposal"]

import rego.v1

# METADATA
# title: "Approving a proposal"
# description: >-
#   A proposal may be approved only if all of these are true:
#
#   (a) it was presented at a general member meeting;
#
#   (b) the Executive Committee voted to approve it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "events"
#   facts:
#     - "discussed-at-meeting"
#     - "event-endorsed"
#   standard: "events.fairgarden.org/policies/event-approval"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# discussed-at-meeting: whether it was presented at a general member meeting;
# true or false
# event-endorsed: whether the Executive Committee voted to approve it;
# true or false
told_fact("discussed-at-meeting") := input.facts["discussed-at-meeting"] if {
	is_boolean(input.facts["discussed-at-meeting"])
}

told_fact("event-endorsed") := input.facts["event-endorsed"] if is_boolean(input.facts["event-endorsed"])

fact_pairs contains [id, value] if {
	some id in ["discussed-at-meeting", "event-endorsed"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["discussed-at-meeting", "event-endorsed"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it was presented at a general member meeting
met contains "discussed" if facts["discussed-at-meeting"] == true

# (b) the Executive Committee voted to approve it
met contains "voted" if facts["event-endorsed"] == true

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
#     discussed: "It is presented or discussed at a general member meeting,
#       so members know of it and can ask questions;
#       that discussion is not approval, and needs no vote of the membership."
#     voted: "The Executive Committee votes to approve it."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
