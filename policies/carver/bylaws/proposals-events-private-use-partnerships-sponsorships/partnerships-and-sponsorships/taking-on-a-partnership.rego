# METADATA
# title: "Taking on a partnership"
# description: >-
#   Nobody commits the garden, or its name, to an outside organization alone.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#taking-on-a-partnership"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "taking-on-a-partnership"
#     title: "Taking on a partnership"
#     comments: "file://./comments.md#taking-on-a-partnership"
#     kind: "permission"
#     topic: "events"
#     subject: "A partnership, sponsorship or other formal relationship"
#     action: "go ahead, or its benefits be accepted"
#     facts:
#       - id: "executive-approved"
#         type: "yes-no"
#         label: "the Executive Committee approved it"
#         negative: "it has not"
#       - id: "committee-approved"
#         type: "yes-no"
#         label: "the Special Projects Committee approved it"
#         negative: "it has not"
#       - id: "discussed-at-meeting"
#         type: "yes-no"
#         label: "it was discussed at a general member meeting"
#         negative: "it was not"
#       - id: "discloses-the-terms"
#         type: "yes-no"
#         label: "its proposal discloses its terms"
#         negative: "it does not"
#         policy: "what-a-partnership-discloses"
#       - id: "parent-requirements-met"
#         type: "yes-no"
#         label: "MLT’s requirements are met"
#         negative: "they are not"
#     requirements:
#       - id: "both"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "executive-approved", is: true}
#             - {fact: "committee-approved", is: true}
#         reason: "Both the Executive Committee and the Special Projects
#           Committee approve it; either may decline one at odds with the
#           garden’s mission, values, community, rules or obligations to MLT."
#       - id: "heard"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "discussed-at-meeting", is: true}
#             - {fact: "discloses-the-terms", is: true}
#         reason: "It is discussed at a general member meeting,
#           and its proposal discloses its purpose and scope,
#           what each side gives, any branding or press, its financial terms,
#           its duration, and what it involves for members."
#       - id: "mlt"
#         condition:
#           match: "all"
#           tests: [{fact: "parent-requirements-met", is: true}]
#         reason: "Any MLT requirement is met first."
#     standard: "procedure.fairgarden.org/policies/partnerships"
package handbook.carver.policies["taking-on-a-partnership"]

import data.handbook.carver.policies["what-a-partnership-discloses"] as what_a_partnership_discloses
import rego.v1

# METADATA
# title: "Taking on a partnership"
# description: >-
#   A partnership, sponsorship or other formal relationship may go ahead,
#   or its benefits be accepted only if all of these are true:
#
#   (a) all of these are true:
#         (i) the Executive Committee approved it;
#         (ii) the Special Projects Committee approved it;
#   (b) all of these are true:
#         (i) it was discussed at a general member meeting;
#         (ii) its proposal discloses its terms;
#   (c) MLT’s requirements are met.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "events"
#   facts:
#     - "executive-approved"
#     - "committee-approved"
#     - "discussed-at-meeting"
#     - "discloses-the-terms"
#     - "parent-requirements-met"
#   answered_by:
#     discloses-the-terms: "what-a-partnership-discloses"
#   standard: "procedure.fairgarden.org/policies/partnerships"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# executive-approved: whether the Executive Committee approved it; true or false
# committee-approved: whether the Special Projects Committee approved it;
# true or false
# discussed-at-meeting: whether it was discussed at a general member meeting;
# true or false
# discloses-the-terms: whether its proposal discloses its terms; true or false
# parent-requirements-met: whether MLT’s requirements are met; true or false
told_fact("executive-approved") := input.facts["executive-approved"] if is_boolean(input.facts["executive-approved"])

told_fact("committee-approved") := input.facts["committee-approved"] if is_boolean(input.facts["committee-approved"])

told_fact("discussed-at-meeting") := input.facts["discussed-at-meeting"] if {
	is_boolean(input.facts["discussed-at-meeting"])
}

told_fact("discloses-the-terms") := input.facts["discloses-the-terms"] if is_boolean(input.facts["discloses-the-terms"])

told_fact("parent-requirements-met") := input.facts["parent-requirements-met"] if {
	is_boolean(input.facts["parent-requirements-met"])
}

fact_pairs contains [id, value] if {
	some id in [
		"executive-approved",
		"committee-approved",
		"discussed-at-meeting",
		"discloses-the-terms",
		"parent-requirements-met",
	]
	value := told_fact(id)
}

# Not told: what what-a-partnership-discloses answers,
# asked with the same facts, when it has every one it needs.
fact_pairs contains ["discloses-the-terms", what_a_partnership_discloses.decision.allow] if {
	not told_yes_no("discloses-the-terms")
	count(what_a_partnership_discloses.decision.missing) == 0
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Whether a fact was told as true or false.
told_yes_no(id) if is_boolean(input.facts[id])

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in [
		"executive-approved",
		"committee-approved",
		"discussed-at-meeting",
		"discloses-the-terms",
		"parent-requirements-met",
	]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) the Executive Committee approved it;
#       (ii) the Special Projects Committee approved it
met contains "both" if {
	facts["executive-approved"] == true
	facts["committee-approved"] == true
}

# (b) all of these are true:
#       (i) it was discussed at a general member meeting;
#       (ii) its proposal discloses its terms
met contains "heard" if {
	facts["discussed-at-meeting"] == true
	facts["discloses-the-terms"] == true
}

# (c) MLT’s requirements are met
met contains "mlt" if facts["parent-requirements-met"] == true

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
#     both: "Both the Executive Committee and the Special Projects Committee
#       approve it; either may decline one at odds with the garden’s mission,
#       values, community, rules or obligations to MLT."
#     heard: "It is discussed at a general member meeting,
#       and its proposal discloses its purpose and scope, what each side gives,
#       any branding or press, its financial terms, its duration,
#       and what it involves for members."
#     mlt: "Any MLT requirement is met first."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
