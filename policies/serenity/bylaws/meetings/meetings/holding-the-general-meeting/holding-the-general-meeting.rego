# METADATA
# title: "Holding the general meeting"
# description: "Everyone knows when the members meet, and is reminded."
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
#     subject: "A general garden meeting"
#     verb: "is"
#     action: "held as it should be"
#     terms:
#       - id: "week"
#         label: "In which week of the month"
#         type: "choice"
#         value: "first"
#         choices: [{id: "first", label: "first"}]
#       - id: "day"
#         label: "On which day of the week"
#         type: "choice"
#         value: "tuesday"
#         choices: [{id: "tuesday", label: "Tuesday"}]
#     facts:
#       - id: "in-season"
#         type: "yes-no"
#         label: "it is the garden season"
#         negative: "it is the off-season"
#       - id: "on-the-set-day"
#         type: "yes-no"
#         label: "it is on the first Tuesday of the month"
#         negative: "it is on another day"
#     requirements:
#       - id: "season"
#         condition: {match: "all", tests: [{fact: "in-season", is: true}]}
#         reason: "Once a month, during the garden season."
#       - id: "tuesday"
#         condition: {match: "all", tests: [{fact: "on-the-set-day", is: true}]}
#         reason: "On the first Tuesday of every month."
#     standard: "meetings.fairgarden.org/policies/regular-meetings"
package handbook.serenity.policies["holding-the-general-meeting"]

import rego.v1

# METADATA
# title: "Holding the general meeting"
# description: >-
#   A general garden meeting is held as it should be only
#   if all of these are true:
#
#   (a) it is the garden season;
#
#   (b) it is on the first Tuesday of the month.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "in-season"
#     - "on-the-set-day"
#   terms:
#     - "week"
#     - "day"
#   standard: "meetings.fairgarden.org/policies/regular-meetings"
decision := {"allow": allow, "reasons": reasons, "missing": missing, "terms": terms}

# What it settles.
terms := {
	# In which week of the month
	"week": "first",
	# On which day of the week
	"day": "tuesday",
}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# in-season: whether it is the garden season; true or false
# on-the-set-day: whether it is on the first Tuesday of the month; true or false
told_fact("in-season") := input.facts["in-season"] if is_boolean(input.facts["in-season"])

told_fact("on-the-set-day") := input.facts["on-the-set-day"] if is_boolean(input.facts["on-the-set-day"])

fact_pairs contains [id, value] if {
	some id in ["in-season", "on-the-set-day"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["in-season", "on-the-set-day"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is the garden season
met contains "season" if facts["in-season"] == true

# (b) it is on the first Tuesday of the month
met contains "tuesday" if facts["on-the-set-day"] == true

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
#     season: "Once a month, during the garden season."
#     tuesday: "On the first Tuesday of every month."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
