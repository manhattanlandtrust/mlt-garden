# METADATA
# title: "Holding the general meeting"
# description: >-
#   The members meet each month to talk over the garden, and decide.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#holding-the-general-meeting"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "holding-the-general-meeting"
#     title: "Holding the general meeting"
#     comments: "file://./comments.md#holding-the-general-meeting"
#     kind: "permission"
#     topic: "meetings"
#     subject: "A general membership meeting"
#     verb: "is"
#     action: "held as it should be"
#     terms:
#       - id: "months"
#         label: "The months it is held in"
#         type: "months"
#         value:
#           - "february"
#           - "march"
#           - "april"
#           - "may"
#           - "june"
#           - "july"
#           - "august"
#           - "september"
#           - "october"
#           - "november"
#       - id: "week"
#         label: "In which week of the month"
#         type: "choice"
#         value: "last"
#         choices: [{id: "last", label: "last"}]
#       - id: "day"
#         label: "On which day of the week"
#         type: "choice"
#         value: "saturday"
#         choices: [{id: "saturday", label: "Saturday"}]
#       - id: "starts"
#         label: "When it starts"
#         type: "time"
#         value: "09:00"
#       - id: "ends"
#         label: "When it ends"
#         type: "time"
#         value: "10:00"
#     facts:
#       - id: "in-season"
#         type: "yes-no"
#         label: "it is February through November"
#         negative: "it is December or January"
#       - id: "on-the-set-day"
#         type: "yes-no"
#         label: "it is on the last Saturday, 9 to 10 a.m."
#         negative: "it is not"
#       - id: "on-the-fallback-day"
#         type: "yes-no"
#         label: "it is the following Saturday, the last one a holiday"
#         negative: "it is not"
#     requirements:
#       - id: "season"
#         condition: {match: "all", tests: [{fact: "in-season", is: true}]}
#         reason: "Once a month, February through November."
#       - id: "day"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "on-the-set-day", is: true}
#             - {fact: "on-the-fallback-day", is: true}
#         reason: "On the last Saturday of the month, from 9:00 to 10:00 a.m.,
#           or the following Saturday when it falls on a holiday."
#     standard: "meetings.fairgarden.org/policies/regular-meetings"
package handbook.carver.policies["holding-the-general-meeting"]

import rego.v1

# METADATA
# title: "Holding the general meeting"
# description: >-
#   A general membership meeting is held as it should be only
#   if all of these are true:
#
#   (a) it is February through November;
#
#   (b) at least one of these is true:
#         (i) it is on the last Saturday, 9 to 10 a.m.;
#         (ii) it is the following Saturday, the last one a holiday.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "in-season"
#     - "on-the-set-day"
#     - "on-the-fallback-day"
#   terms:
#     - "months"
#     - "week"
#     - "day"
#     - "starts"
#     - "ends"
#   standard: "meetings.fairgarden.org/policies/regular-meetings"
decision := {"allow": allow, "reasons": reasons, "missing": missing, "terms": terms}

# What it settles.
terms := {
	# The months it is held in
	"months": ["february", "march", "april", "may", "june", "july", "august", "september", "october", "november"],
	# In which week of the month
	"week": "last",
	# On which day of the week
	"day": "saturday",
	# When it starts
	"starts": "09:00",
	# When it ends
	"ends": "10:00",
}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# in-season: whether it is February through November; true or false
# on-the-set-day: whether it is on the last Saturday, 9 to 10 a.m.;
# true or false
# on-the-fallback-day: whether it is the following Saturday,
# the last one a holiday; true or false
told_fact("in-season") := input.facts["in-season"] if is_boolean(input.facts["in-season"])

told_fact("on-the-set-day") := input.facts["on-the-set-day"] if is_boolean(input.facts["on-the-set-day"])

told_fact("on-the-fallback-day") := input.facts["on-the-fallback-day"] if is_boolean(input.facts["on-the-fallback-day"])

fact_pairs contains [id, value] if {
	some id in ["in-season", "on-the-set-day", "on-the-fallback-day"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["in-season", "on-the-set-day", "on-the-fallback-day"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is February through November
met contains "season" if facts["in-season"] == true

# (b) at least one of these is true:
#       (i) it is on the last Saturday, 9 to 10 a.m.;
#       (ii) it is the following Saturday, the last one a holiday
met contains "day" if facts["on-the-set-day"] == true

met contains "day" if facts["on-the-fallback-day"] == true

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
#     season: "Once a month, February through November."
#     day: "On the last Saturday of the month, from 9:00 to 10:00 a.m.,
#       or the following Saturday when it falls on a holiday."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
