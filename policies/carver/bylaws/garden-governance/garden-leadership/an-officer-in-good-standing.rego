# METADATA
# title: "An officer in good standing"
# description: "Those who run the garden are there to run it."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#an-officer-in-good-standing"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "an-officer-in-good-standing"
#     title: "An officer in good standing"
#     comments: "file://./comments.md#an-officer-in-good-standing"
#     kind: "permission"
#     topic: "officers"
#     subject: "An Executive Committee member"
#     action: "stay in good standing as an officer"
#     facts:
#       - id: "meetings-attended"
#         type: "number"
#         label: "the scheduled meetings they attended"
#       - id: "meetings-held"
#         type: "number"
#         label: "the scheduled meetings held while they served"
#       - id: "meetings-missed-in-a-row"
#         type: "number"
#         label: "the scheduled meetings in a row they have missed"
#     requirements:
#       - id: "attendance"
#         condition:
#           match: "all"
#           tests:
#             - fact: "meetings-attended"
#               compare: "at-least"
#               to:
#                 share: {numerator: 75, denominator: 100, of: "meetings-held"}
#             - fact: "meetings-missed-in-a-row"
#               compare: "less-than"
#               to: {number: 3}
#         reason: "They attend at least 75% of the scheduled Executive Committee
#           and general meetings held while they serve, February to November,
#           and miss no more than two in a row; canceled meetings do not count.
#           Otherwise they may be removed from their position by
#           membership vote."
#     standard: "membership.fairgarden.org/policies/officer-standing"
package handbook.carver.policies["an-officer-in-good-standing"]

import rego.v1

# METADATA
# title: "An officer in good standing"
# description: "An Executive Committee member may stay in good standing as an
#   officer only if all of these are true:\n  (i) the scheduled meetings they
#   attended is at least 75% of the scheduled meetings held
#   while they served;\n  (ii) the scheduled meetings in a row they have missed
#   is less than 3."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "meetings-attended"
#     - "meetings-held"
#     - "meetings-missed-in-a-row"
#   standard: "membership.fairgarden.org/policies/officer-standing"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# meetings-attended: the scheduled meetings they attended; a number
# meetings-held: the scheduled meetings held while they served; a number
# meetings-missed-in-a-row: the scheduled meetings in a row they have missed;
# a number
told_fact("meetings-attended") := input.facts["meetings-attended"] if is_number(input.facts["meetings-attended"])

told_fact("meetings-held") := input.facts["meetings-held"] if is_number(input.facts["meetings-held"])

told_fact("meetings-missed-in-a-row") := input.facts["meetings-missed-in-a-row"] if {
	is_number(input.facts["meetings-missed-in-a-row"])
}

fact_pairs contains [id, value] if {
	some id in ["meetings-attended", "meetings-held", "meetings-missed-in-a-row"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["meetings-attended", "meetings-held", "meetings-missed-in-a-row"]; not id in told]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) the scheduled meetings they attended is at least 75% of the
#           scheduled meetings held while they served;
#       (ii) the scheduled meetings in a row they have missed is less than 3
met contains "attendance" if {
	hundredths(facts["meetings-attended"]) * 100 >= 75 * hundredths(facts["meetings-held"])
	facts["meetings-missed-in-a-row"] < 3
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
#     attendance: "They attend at least 75% of the scheduled Executive Committee
#       and general meetings held while they serve, February to November,
#       and miss no more than two in a row; canceled meetings do not count.
#       Otherwise they may be removed from their position by membership vote."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
