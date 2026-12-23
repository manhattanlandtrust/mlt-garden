# METADATA
# title: "Reserving a plot early"
# description: >-
#   Nobody waits weeks for the next workday or meeting to start gardening.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#reserving-a-plot-early"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "reserving-a-plot-early"
#     title: "Reserving a plot early"
#     comments: "file://./comments.md#reserving-a-plot-early"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A prospective member"
#     action: "reserve a plot and begin before finishing joining"
#     facts:
#       - id: "only-hours-or-meeting-left"
#         type: "yes-no"
#         label: "only the volunteer hours or a meeting is left"
#         negative: "more is left"
#       - id: "days-to-next-chance"
#         type: "number"
#         label: "the time until the next workday or meeting"
#         unit: "days"
#       - id: "executive-agreed"
#         type: "yes-no"
#         label: "the Executive Committee agreed"
#         negative: "it has not"
#     requirements:
#       - id: "waiting"
#         condition:
#           match: "all"
#           tests:
#             - fact: "only-hours-or-meeting-left"
#               is: true
#             - fact: "days-to-next-chance"
#               compare: "at-least"
#               to: {number: 15}
#             - fact: "executive-agreed"
#               is: true
#         reason: "Only when all that is left is volunteer hours or a meeting,
#           the next workday or meeting is more than two weeks away,
#           and the Executive Committee agrees."
#     standard: "operations.fairgarden.org/policies/early-reservation"
package handbook.carver.policies["reserving-a-plot-early"]

import rego.v1

# METADATA
# title: "Reserving a plot early"
# description: >-
#   A prospective member may reserve a plot and begin before finishing joining
#   only if all of these are true:
#     (i) only the volunteer hours or a meeting is left;
#     (ii) the time until the next workday or meeting is at least 15 days;
#     (iii) the Executive Committee agreed.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "only-hours-or-meeting-left"
#     - "days-to-next-chance"
#     - "executive-agreed"
#   standard: "operations.fairgarden.org/policies/early-reservation"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# only-hours-or-meeting-left: whether only the volunteer hours
# or a meeting is left; true or false
# days-to-next-chance: the time until the next workday or meeting;
# a number of days
# executive-agreed: whether the Executive Committee agreed; true or false
told_fact("only-hours-or-meeting-left") := input.facts["only-hours-or-meeting-left"] if {
	is_boolean(input.facts["only-hours-or-meeting-left"])
}

told_fact("days-to-next-chance") := input.facts["days-to-next-chance"] if is_number(input.facts["days-to-next-chance"])

told_fact("executive-agreed") := input.facts["executive-agreed"] if is_boolean(input.facts["executive-agreed"])

fact_pairs contains [id, value] if {
	some id in ["only-hours-or-meeting-left", "days-to-next-chance", "executive-agreed"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["only-hours-or-meeting-left", "days-to-next-chance", "executive-agreed"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) only the volunteer hours or a meeting is left;
#       (ii) the time until the next workday or meeting is at least 15 days;
#       (iii) the Executive Committee agreed
met contains "waiting" if {
	facts["only-hours-or-meeting-left"] == true
	facts["days-to-next-chance"] >= 15
	facts["executive-agreed"] == true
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
#     waiting: "Only when all that is left is volunteer hours or a meeting,
#       the next workday or meeting is more than two weeks away,
#       and the Executive Committee agrees."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
