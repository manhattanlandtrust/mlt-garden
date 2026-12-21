# METADATA
# title: "Proposing in time"
# description: >-
#   There is time to discuss a proposal, and get the approvals it needs.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#proposing-in-time"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "proposing-in-time"
#     title: "Proposing in time"
#     comments: "file://./comments.md#proposing-in-time"
#     kind: "permission"
#     topic: "events"
#     subject: "A proposal for an event"
#     verb: "is"
#     action: "in time"
#     facts:
#       - id: "needs-a-permit"
#         type: "yes-no"
#         label: "it needs a permit, or MLT’s approval"
#         negative: "it needs neither"
#       - id: "days-ahead"
#         type: "number"
#         label: "the time between the proposal and the event"
#         unit: "days"
#     requirements:
#       - id: "six-weeks"
#         condition:
#           match: "all"
#           tests: [{fact: "days-ahead", compare: "at-least", to: {number: 42}}]
#         unless: {match: "all", tests: [{fact: "needs-a-permit", is: false}]}
#         reason: "At least six weeks before the event,
#           where it needs a permit or approval from MLT,
#           which needs 30 days’ notice."
#     standard: "events.fairgarden.org/policies/permits"
package handbook.carver.policies["proposing-in-time"]

import rego.v1

# METADATA
# title: "Proposing in time"
# description: >-
#   A proposal for an event is in time only if the time between the proposal
#   and the event is at least 42 days, unless it needs neither.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "events"
#   facts:
#     - "needs-a-permit"
#     - "days-ahead"
#   standard: "events.fairgarden.org/policies/permits"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# needs-a-permit: whether it needs a permit, or MLT’s approval; true or false
# days-ahead: the time between the proposal and the event; a number of days
told_fact("needs-a-permit") := input.facts["needs-a-permit"] if is_boolean(input.facts["needs-a-permit"])

told_fact("days-ahead") := input.facts["days-ahead"] if is_number(input.facts["days-ahead"])

fact_pairs contains [id, value] if {
	some id in ["needs-a-permit", "days-ahead"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["needs-a-permit", "days-ahead"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time between the proposal and the event is at least 42 days,
#     unless it needs neither
met contains "six-weeks" if facts["days-ahead"] >= 42

# When (a) is not asked.
waived contains "six-weeks" if facts["needs-a-permit"] == false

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
#     "six-weeks": "At least six weeks before the event,
#       where it needs a permit or approval from MLT,
#       which needs 30 days’ notice."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
