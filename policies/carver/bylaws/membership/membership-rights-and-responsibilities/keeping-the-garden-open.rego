# METADATA
# title: "Keeping the garden open"
# description: "The community can enjoy the garden only when a member is there."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#keeping-the-garden-open"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "keeping-the-garden-open"
#     title: "Keeping the garden open"
#     comments: "file://./comments.md#keeping-the-garden-open"
#     kind: "permission"
#     topic: "spaces"
#     subject: "The garden"
#     verb: "is"
#     action: "open enough to the public"
#     facts:
#       - id: "weekly-open-hours"
#         type: "number"
#         label: "the hours a week it is open"
#         unit: "hours"
#       - id: "posted-hours"
#         type: "number"
#         label: "the hours a week posted"
#         unit: "hours"
#       - id: "weekend-posted-hours"
#         type: "number"
#         label: "the posted hours on a weekend"
#         unit: "hours"
#     requirements:
#       - id: "twenty"
#         condition:
#           match: "all"
#           tests:
#             - fact: "weekly-open-hours"
#               compare: "at-least"
#               to: {number: 20}
#         reason: "The city requires it open 20 hours a week."
#       - id: "posted"
#         condition:
#           match: "all"
#           tests:
#             - fact: "posted-hours"
#               compare: "at-least"
#               to: {number: 10}
#             - fact: "weekend-posted-hours"
#               compare: "at-least"
#               to: {number: 5}
#         reason: "At least 10 of them posted, and at least 5 of those on
#           a weekend."
#     standard: "operations.fairgarden.org/policies/public-hours"
package handbook.carver.policies["keeping-the-garden-open"]

import rego.v1

# METADATA
# title: "Keeping the garden open"
# description: >-
#   The garden is open enough to the public only if all of these are true:
#
#   (a) the hours a week it is open is at least 20 hours;
#
#   (b) all of these are true:
#         (i) the hours a week posted is at least 10 hours;
#         (ii) the posted hours on a weekend is at least 5 hours.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "weekly-open-hours"
#     - "posted-hours"
#     - "weekend-posted-hours"
#   standard: "operations.fairgarden.org/policies/public-hours"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# weekly-open-hours: the hours a week it is open; a number of hours
# posted-hours: the hours a week posted; a number of hours
# weekend-posted-hours: the posted hours on a weekend; a number of hours
told_fact("weekly-open-hours") := input.facts["weekly-open-hours"] if is_number(input.facts["weekly-open-hours"])

told_fact("posted-hours") := input.facts["posted-hours"] if is_number(input.facts["posted-hours"])

told_fact("weekend-posted-hours") := input.facts["weekend-posted-hours"] if {
	is_number(input.facts["weekend-posted-hours"])
}

fact_pairs contains [id, value] if {
	some id in ["weekly-open-hours", "posted-hours", "weekend-posted-hours"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["weekly-open-hours", "posted-hours", "weekend-posted-hours"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the hours a week it is open is at least 20 hours
met contains "twenty" if facts["weekly-open-hours"] >= 20

# (b) all of these are true:
#       (i) the hours a week posted is at least 10 hours;
#       (ii) the posted hours on a weekend is at least 5 hours
met contains "posted" if {
	facts["posted-hours"] >= 10
	facts["weekend-posted-hours"] >= 5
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
#     twenty: "The city requires it open 20 hours a week."
#     posted: "At least 10 of them posted, and at least 5 of those on
#       a weekend."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
