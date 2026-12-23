# METADATA
# title: "Becoming a participant"
# description: >-
#   Whoever joins the garden is known to it first, and knows its by-laws.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#becoming-a-participant"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "becoming-a-participant"
#     title: "Becoming a participant"
#     comments: "file://./comments.md#becoming-a-participant"
#     kind: "permission"
#     topic: "membership"
#     subject: "Someone interested"
#     action: "begin a probationary period, as a member or a volunteer"
#     facts:
#       - id: "application-reviewed"
#         type: "yes-no"
#         label: "the Executive Committee reviewed their application"
#         negative: "their application has not been reviewed"
#       - id: "welcomed-at-a-meeting"
#         type: "yes-no"
#         label: "the members passed a motion to accept them"
#         negative: "the members have not accepted them"
#       - id: "went-to-orientation"
#         type: "yes-no"
#         label: "the Executive Committee met them and went over the by-laws"
#         negative: "nobody has gone over the by-laws with them"
#     requirements:
#       - id: "applied"
#         condition:
#           match: "all"
#           tests: [{fact: "application-reviewed", is: true}]
#         reason: "They fill out a membership application form,
#           which the Executive Committee reviews."
#       - id: "accepted"
#         condition:
#           match: "all"
#           tests: [{fact: "welcomed-at-a-meeting", is: true}]
#         reason: "The garden membership passes a motion to accept them as
#           a participant."
#       - id: "met"
#         condition:
#           match: "all"
#           tests: [{fact: "went-to-orientation", is: true}]
#         reason: "The Executive Committee meets them to go over the by-laws,
#           in particular the membership requirements."
#     standard: "membership.fairgarden.org/policies/joining"
package handbook.serenity.policies["becoming-a-participant"]

import rego.v1

# METADATA
# title: "Becoming a participant"
# description: >-
#   Someone interested may begin a probationary period,
#   as a member or a volunteer only if all of these are true:
#
#   (a) the Executive Committee reviewed their application;
#
#   (b) the members passed a motion to accept them;
#
#   (c) the Executive Committee met them and went over the by-laws.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "application-reviewed"
#     - "welcomed-at-a-meeting"
#     - "went-to-orientation"
#   standard: "membership.fairgarden.org/policies/joining"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# application-reviewed: whether the Executive Committee reviewed their
# application; true or false
# welcomed-at-a-meeting: whether the members passed a motion to accept them;
# true or false
# went-to-orientation: whether the Executive Committee met them
# and went over the by-laws; true or false
told_fact("application-reviewed") := input.facts["application-reviewed"] if {
	is_boolean(input.facts["application-reviewed"])
}

told_fact("welcomed-at-a-meeting") := input.facts["welcomed-at-a-meeting"] if {
	is_boolean(input.facts["welcomed-at-a-meeting"])
}

told_fact("went-to-orientation") := input.facts["went-to-orientation"] if is_boolean(input.facts["went-to-orientation"])

fact_pairs contains [id, value] if {
	some id in ["application-reviewed", "welcomed-at-a-meeting", "went-to-orientation"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["application-reviewed", "welcomed-at-a-meeting", "went-to-orientation"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the Executive Committee reviewed their application
met contains "applied" if facts["application-reviewed"] == true

# (b) the members passed a motion to accept them
met contains "accepted" if facts["welcomed-at-a-meeting"] == true

# (c) the Executive Committee met them and went over the by-laws
met contains "met" if facts["went-to-orientation"] == true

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
#     applied: "They fill out a membership application form,
#       which the Executive Committee reviews."
#     accepted: "The garden membership passes a motion to accept them as
#       a participant."
#     met: "The Executive Committee meets them to go over the by-laws,
#       in particular the membership requirements."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
