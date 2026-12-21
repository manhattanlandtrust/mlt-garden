# METADATA
# title: "A sponsored organization"
# description: >-
#   An organization with a broader relationship with the garden keeps in touch
#   with it, and gives back.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-sponsored-organization"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-sponsored-organization"
#     title: "A sponsored organization"
#     comments: "file://./comments.md#a-sponsored-organization"
#     kind: "permission"
#     topic: "membership"
#     subject: "An organization"
#     action: "be a sponsored organization"
#     facts:
#       - id: "group-requirements-met"
#         type: "yes-no"
#         label: "it meets every requirement of a group organization"
#         negative: "it does not"
#       - id: "representative-meetings"
#         type: "number"
#         label: "the general meetings a representative attended this season"
#       - id: "in-touch"
#         type: "yes-no"
#         label: "it keeps Garden Leadership told"
#         negative: "it does not"
#       - id: "terms-kept"
#         type: "yes-no"
#         label: "it keeps to its terms and the rules"
#         negative: "it does not"
#       - id: "contribution-accepted"
#         type: "yes-no"
#         label: "its annual contribution was accepted"
#         negative: "it has none accepted"
#     requirements:
#       - id: "group"
#         condition:
#           match: "all"
#           tests: [{fact: "group-requirements-met", is: true}]
#         reason: "It meets every requirement of a group organization."
#       - id: "meetings"
#         condition:
#           match: "all"
#           tests:
#             - fact: "representative-meetings"
#               compare: "at-least"
#               to: {number: 2}
#         reason: "At least one of its one or two official representatives
#           attends at least two general membership meetings each
#           growing season."
#       - id: "in-touch"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "in-touch", is: true}
#             - {fact: "terms-kept", is: true}
#         reason: "It keeps in regular touch with Garden Leadership about its
#           use of the garden, and keeps to its agreed visibility,
#           signage and promotional terms, and every Garden
#           and MLT requirement."
#       - id: "contribution"
#         condition:
#           match: "all"
#           tests: [{fact: "contribution-accepted", is: true}]
#         reason: "It gives an annual contribution,
#           proposed and accepted by the membership,
#           or one Garden Leadership and MLT approve instead, in kind among it."
#     standard: "membership.fairgarden.org/policies/sponsored-organizations"
package handbook.carver.policies["a-sponsored-organization"]

import rego.v1

# METADATA
# title: "A sponsored organization"
# description: >-
#   An organization may be a sponsored organization only
#   if all of these are true:
#
#   (a) it meets every requirement of a group organization;
#
#   (b) the general meetings a representative attended this season is at
#   least 2;
#
#   (c) all of these are true:
#         (i) it keeps Garden Leadership told;
#         (ii) it keeps to its terms and the rules;
#   (d) its annual contribution was accepted.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "group-requirements-met"
#     - "representative-meetings"
#     - "in-touch"
#     - "terms-kept"
#     - "contribution-accepted"
#   standard: "membership.fairgarden.org/policies/sponsored-organizations"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# group-requirements-met: whether it meets every requirement of a group
# organization; true or false
# representative-meetings: the general meetings a representative attended this
# season; a number
# in-touch: whether it keeps Garden Leadership told; true or false
# terms-kept: whether it keeps to its terms and the rules; true or false
# contribution-accepted: whether its annual contribution was accepted;
# true or false
told_fact("group-requirements-met") := input.facts["group-requirements-met"] if {
	is_boolean(input.facts["group-requirements-met"])
}

told_fact("representative-meetings") := input.facts["representative-meetings"] if {
	is_number(input.facts["representative-meetings"])
}

told_fact("in-touch") := input.facts["in-touch"] if is_boolean(input.facts["in-touch"])

told_fact("terms-kept") := input.facts["terms-kept"] if is_boolean(input.facts["terms-kept"])

told_fact("contribution-accepted") := input.facts["contribution-accepted"] if {
	is_boolean(input.facts["contribution-accepted"])
}

fact_pairs contains [id, value] if {
	some id in ["group-requirements-met", "representative-meetings", "in-touch", "terms-kept", "contribution-accepted"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["group-requirements-met", "representative-meetings", "in-touch", "terms-kept", "contribution-accepted"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it meets every requirement of a group organization
met contains "group" if facts["group-requirements-met"] == true

# (b) the general meetings a representative attended this season is at least 2
met contains "meetings" if facts["representative-meetings"] >= 2

# (c) all of these are true:
#       (i) it keeps Garden Leadership told;
#       (ii) it keeps to its terms and the rules
met contains "in-touch" if {
	facts["in-touch"] == true
	facts["terms-kept"] == true
}

# (d) its annual contribution was accepted
met contains "contribution" if facts["contribution-accepted"] == true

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
#     group: "It meets every requirement of a group organization."
#     meetings: "At least one of its one or two official representatives attends
#       at least two general membership meetings each growing season."
#     "in-touch": "It keeps in regular touch with Garden Leadership about its
#       use of the garden, and keeps to its agreed visibility,
#       signage and promotional terms, and every Garden and MLT requirement."
#     contribution: "It gives an annual contribution,
#       proposed and accepted by the membership,
#       or one Garden Leadership and MLT approve instead, in kind among it."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
