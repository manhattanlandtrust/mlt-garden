# METADATA
# title: "A member’s share"
# description: >-
#   Everything in the garden comes from its members’ volunteer work.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-members-share"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-members-share"
#     title: "A member’s share"
#     comments: "file://./comments.md#a-members-share"
#     kind: "permission"
#     topic: "volunteers"
#     subject: "A member"
#     verb: "is"
#     action: "doing their share this season"
#     facts:
#       - id: "work-hours"
#         type: "number"
#         label: "the volunteer hours they have logged this season"
#         unit: "hours"
#       - id: "scheduled-hours"
#         type: "number"
#         label: "the hours they have kept the garden open this year"
#         unit: "hours"
#       - id: "workdays-attended"
#         type: "number"
#         label: "the Official Workdays they attended"
#       - id: "led-an-event"
#         type: "yes-no"
#         label: "they led an event or a Workday"
#         negative: "they have led neither"
#     requirements:
#       - id: "hours"
#         condition:
#           match: "all"
#           tests: [{fact: "work-hours", compare: "at-least", to: {number: 24}}]
#         reason: "They volunteer at least 24 hours a season on general garden
#           maintenance, logged."
#       - id: "open"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "scheduled-hours", compare: "at-least", to: {number: 24}}
#         reason: "They keep the garden open to the public at least 24 hours
#           over the year, which can run with their volunteer work,
#           posting 2 hours a month on the calendar in the season."
#       - id: "workdays"
#         condition:
#           match: "all"
#           tests:
#             - fact: "workdays-attended"
#               compare: "at-least"
#               to: {number: 2}
#             - fact: "led-an-event"
#               is: true
#         reason: "They attend at least two Official Workdays a season,
#           and lead one event or one Workday."
#     standard: "membership.fairgarden.org/policies/contribution"
package handbook.carver.policies["a-members-share"]

import rego.v1

# METADATA
# title: "A member’s share"
# description: >-
#   A member is doing their share this season only if all of these are true:
#
#   (a) the volunteer hours they have logged this season is at least 24 hours;
#
#   (b) the hours they have kept the garden open this year is at least 24 hours;
#
#   (c) all of these are true:
#         (i) the Official Workdays they attended is at least 2;
#         (ii) they led an event or a Workday.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "volunteers"
#   facts:
#     - "work-hours"
#     - "scheduled-hours"
#     - "workdays-attended"
#     - "led-an-event"
#   standard: "membership.fairgarden.org/policies/contribution"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# work-hours: the volunteer hours they have logged this season;
# a number of hours
# scheduled-hours: the hours they have kept the garden open this year;
# a number of hours
# workdays-attended: the Official Workdays they attended; a number
# led-an-event: whether they led an event or a Workday; true or false
told_fact("work-hours") := input.facts["work-hours"] if is_number(input.facts["work-hours"])

told_fact("scheduled-hours") := input.facts["scheduled-hours"] if is_number(input.facts["scheduled-hours"])

told_fact("workdays-attended") := input.facts["workdays-attended"] if is_number(input.facts["workdays-attended"])

told_fact("led-an-event") := input.facts["led-an-event"] if is_boolean(input.facts["led-an-event"])

fact_pairs contains [id, value] if {
	some id in ["work-hours", "scheduled-hours", "workdays-attended", "led-an-event"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["work-hours", "scheduled-hours", "workdays-attended", "led-an-event"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the volunteer hours they have logged this season is at least 24 hours
met contains "hours" if facts["work-hours"] >= 24

# (b) the hours they have kept the garden open this year is at least 24 hours
met contains "open" if facts["scheduled-hours"] >= 24

# (c) all of these are true:
#       (i) the Official Workdays they attended is at least 2;
#       (ii) they led an event or a Workday
met contains "workdays" if {
	facts["workdays-attended"] >= 2
	facts["led-an-event"] == true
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
#     hours: "They volunteer at least 24 hours a season on general garden
#       maintenance, logged."
#     open: "They keep the garden open to the public at least 24 hours over the
#       year, which can run with their volunteer work,
#       posting 2 hours a month on the calendar in the season."
#     workdays: "They attend at least two Official Workdays a season,
#       and lead one event or one Workday."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
