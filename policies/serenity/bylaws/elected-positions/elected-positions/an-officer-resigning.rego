# METADATA
# title: "An officer resigning"
# description: >-
#   An officer who cannot go on says so in time for someone else to step in.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#an-officer-resigning"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "an-officer-resigning"
#     title: "An officer resigning"
#     comments: "file://./comments.md#an-officer-resigning"
#     kind: "permission"
#     topic: "officers"
#     subject: "An officer"
#     verb: "is"
#     action: "resigning as they should"
#     facts:
#       - id: "in-writing"
#         type: "yes-no"
#         label: "they told the Executive Committee in writing"
#         negative: "they did not write"
#       - id: "resignation-notice"
#         type: "number"
#         label: "the notice they gave"
#         unit: "days"
#       - id: "circumstances-prevent"
#         type: "yes-no"
#         label: "the circumstances do not allow it"
#         negative: "nothing prevents it"
#     requirements:
#       - id: "in-writing"
#         condition: {match: "all", tests: [{fact: "in-writing", is: true}]}
#         reason: "They tell the Executive Committee of their resignation
#           in writing."
#       - id: "notice"
#         condition:
#           match: "all"
#           tests:
#             - fact: "resignation-notice"
#               compare: "at-least"
#               to: {number: 14}
#         unless:
#           match: "all"
#           tests: [{fact: "circumstances-prevent", is: true}]
#         reason: "They try to give two weeks’ notice,
#           depending on the circumstances."
#     standard: "membership.fairgarden.org/policies/resignation"
package handbook.serenity.policies["an-officer-resigning"]

import rego.v1

# METADATA
# title: "An officer resigning"
# description: >-
#   An officer is resigning as they should only if all of these are true:
#
#   (a) they told the Executive Committee in writing;
#
#   (b) the notice they gave is at least 14 days,
#   unless the circumstances do not allow it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "in-writing"
#     - "resignation-notice"
#     - "circumstances-prevent"
#   standard: "membership.fairgarden.org/policies/resignation"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# in-writing: whether they told the Executive Committee in writing;
# true or false
# resignation-notice: the notice they gave; a number of days
# circumstances-prevent: whether the circumstances do not allow it;
# true or false
told_fact("in-writing") := input.facts["in-writing"] if is_boolean(input.facts["in-writing"])

told_fact("resignation-notice") := input.facts["resignation-notice"] if is_number(input.facts["resignation-notice"])

told_fact("circumstances-prevent") := input.facts["circumstances-prevent"] if {
	is_boolean(input.facts["circumstances-prevent"])
}

fact_pairs contains [id, value] if {
	some id in ["in-writing", "resignation-notice", "circumstances-prevent"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["in-writing", "resignation-notice", "circumstances-prevent"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they told the Executive Committee in writing
met contains "in-writing" if facts["in-writing"] == true

# (b) the notice they gave is at least 14 days, unless the circumstances do not
#     allow it
met contains "notice" if facts["resignation-notice"] >= 14

# When (b) is not asked.
waived contains "notice" if facts["circumstances-prevent"] == true

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
	not id in waived
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     "in-writing": "They tell the Executive Committee of their resignation
#       in writing."
#     notice: "They try to give two weeks’ notice,
#       depending on the circumstances."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
