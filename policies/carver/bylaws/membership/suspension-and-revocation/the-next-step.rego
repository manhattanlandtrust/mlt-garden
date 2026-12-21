# METADATA
# title: "The next step of enforcement"
# description: >-
#   Most problems are corrected by a word; the garden escalates only as far as
#   it must.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-next-step-of-enforcement"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-next-step"
#     title: "The next step of enforcement"
#     comments: "file://./comments.md#the-next-step-of-enforcement"
#     kind: "choice"
#     topic: "conduct"
#     lead: "For a violation, the next step is"
#     facts:
#       - id: "severity"
#         type: "choice"
#         label: "what it is"
#         choices:
#           - id: "correctable"
#             label: "one the member can correct from a reminder"
#           - id: "grave"
#             label: "one that starts at a suspension"
#           - id: "serious"
#             label: "a serious or unsafe violation"
#       - id: "last-step"
#         type: "choice"
#         label: "the last step already taken"
#         choices:
#           - {id: "none", label: "none yet"}
#           - {id: "reminded", label: "a verbal reminder"}
#           - {id: "first-notice", label: "a first written notice"}
#           - {id: "final-notice", label: "a final written notice"}
#           - {id: "suspended", label: "a suspension of privileges"}
#           - {id: "revoked", label: "revocation for the season"}
#     outcomes:
#       - id: "reminder"
#         label: "a verbal reminder"
#       - id: "first-notice"
#         label: "a first written notice from Garden Leadership"
#       - id: "final-notice"
#         label: "a second, final written notice, with ten days to remedy it"
#       - id: "suspension"
#         label: "a suspension of privileges, by membership vote"
#       - id: "revocation"
#         label: "revocation for the season, without refund, by membership vote"
#       - id: "permanent"
#         label: "permanent revocation, without refund, by membership vote"
#       - id: "immediate"
#         label: "immediate suspension, or revocation for the season"
#     cases:
#       - id: "serious"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "severity", among: ["serious"]}
#             - {fact: "last-step", among: ["none"]}
#         outcome: "immediate"
#       - id: "grave"
#         condition:
#           match: "all"
#           tests:
#             - fact: "severity"
#               among: ["grave"]
#             - fact: "last-step"
#               among: ["none", "reminded", "first-notice", "final-notice"]
#         outcome: "suspension"
#       - id: "first"
#         condition:
#           match: "all"
#           tests: [{fact: "last-step", among: ["none"]}]
#         outcome: "reminder"
#       - id: "second"
#         condition:
#           match: "all"
#           tests: [{fact: "last-step", among: ["reminded"]}]
#         outcome: "first-notice"
#       - id: "third"
#         condition:
#           match: "all"
#           tests: [{fact: "last-step", among: ["first-notice"]}]
#         outcome: "final-notice"
#       - id: "fourth"
#         condition:
#           match: "all"
#           tests: [{fact: "last-step", among: ["final-notice"]}]
#         outcome: "suspension"
#       - id: "fifth"
#         condition:
#           match: "all"
#           tests: [{fact: "last-step", among: ["suspended"]}]
#         outcome: "revocation"
#     otherwise: "permanent"
#     standard: "membership.fairgarden.org/policies/discipline"
package handbook.carver.policies["the-next-step"]

import rego.v1

# METADATA
# title: "The next step of enforcement"
# description: "For a violation, the next step is the first of these
#   that applies:\n(a) immediate suspension, or revocation for the season,
#   if all of these are true:\n      (i) what it is is a serious
#   or unsafe violation;\n      (ii) the last step already taken is none
#   yet;\n(b) a suspension of privileges, by membership vote,
#   if all of these are true:\n      (i) what it is is one
#   that starts at a suspension;\n      (ii) the last step already taken is none
#   yet, a verbal reminder, a first written notice,
#   or a final written notice;\n(c) a verbal reminder,
#   if the last step already taken is none yet;\n(d) a first written notice from
#   Garden Leadership, if the last step already taken is a verbal reminder;\n(e)
#   a second, final written notice, with ten days to remedy it,
#   if the last step already taken is a first written notice;\n(f) a suspension
#   of privileges, by membership vote, if the last step already taken is a final
#   written notice;\n(g) revocation for the season, without refund,
#   by membership vote, if the last step already taken is a suspension of
#   privileges;\n(h) permanent revocation, without refund, by membership vote,
#   in any other case."
# entrypoint: true
# custom:
#   kind: choice
#   topic: "conduct"
#   facts:
#     - "severity"
#     - "last-step"
#   standard: "membership.fairgarden.org/policies/discipline"
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# severity: what it is; one of correctable, grave, serious
# last-step: the last step already taken; one of none, reminded, first-notice,
# final-notice, suspended, revoked
told_fact("severity") := input.facts.severity if {
	is_string(input.facts.severity)
	input.facts.severity in {"correctable", "grave", "serious"}
}

told_fact("last-step") := input.facts["last-step"] if {
	is_string(input.facts["last-step"])
	input.facts["last-step"] in {"none", "reminded", "first-notice", "final-notice", "suspended", "revoked"}
}

fact_pairs contains [id, value] if {
	some id in ["severity", "last-step"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["severity", "last-step"]; not id in told]

# (a) immediate suspension, or revocation for the season,
#     if all of these are true:
#       (i) what it is is a serious or unsafe violation;
#       (ii) the last step already taken is none yet
fits contains "serious" if {
	facts.severity == "serious"
	facts["last-step"] == "none"
}

# (b) a suspension of privileges, by membership vote, if all of these are true:
#       (i) what it is is one that starts at a suspension;
#       (ii) the last step already taken is none yet, a verbal reminder,
#            a first written notice, or a final written notice
fits contains "grave" if {
	facts.severity == "grave"
	facts["last-step"] in {"none", "reminded", "first-notice", "final-notice"}
}

# (c) a verbal reminder, if the last step already taken is none yet
fits contains "first" if facts["last-step"] == "none"

# (d) a first written notice from Garden Leadership,
#     if the last step already taken is a verbal reminder
fits contains "second" if facts["last-step"] == "reminded"

# (e) a second, final written notice, with ten days to remedy it,
#     if the last step already taken is a first written notice
fits contains "third" if facts["last-step"] == "first-notice"

# (f) a suspension of privileges, by membership vote,
#     if the last step already taken is a final written notice
fits contains "fourth" if facts["last-step"] == "final-notice"

# (g) revocation for the season, without refund, by membership vote,
#     if the last step already taken is a suspension of privileges
fits contains "fifth" if facts["last-step"] == "suspended"

default first_fit := "permanent"

# The first case that fits is the answer, and otherwise the last.
first_fit := "immediate" if {
	"serious" in fits
} else := "suspension" if {
	"grave" in fits
} else := "reminder" if {
	"first" in fits
} else := "first-notice" if {
	"second" in fits
} else := "final-notice" if {
	"third" in fits
} else := "suspension" if {
	"fourth" in fits
} else := "revocation" if {
	"fifth" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {
	"reminder": "a verbal reminder",
	"first-notice": "a first written notice from Garden Leadership",
	"final-notice": "a second, final written notice, with ten days to remedy it",
	"suspension": "a suspension of privileges, by membership vote",
	"revocation": "revocation for the season, without refund, by membership vote",
	"permanent": "permanent revocation, without refund, by membership vote",
	"immediate": "immediate suspension, or revocation for the season",
}
