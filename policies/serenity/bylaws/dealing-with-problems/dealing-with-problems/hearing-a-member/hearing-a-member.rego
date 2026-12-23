# METADATA
# title: "Hearing a member"
# description: "Nobody is judged before they are heard, and offered help."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#hearing-a-member"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "hearing-a-member"
#     title: "Hearing a member"
#     comments: "file://./comments.md#hearing-a-member"
#     kind: "permission"
#     topic: "grievances"
#     subject: "The garden"
#     action: "decide what comes next for a member with a problem"
#     facts:
#       - id: "had-a-chance-to-explain"
#         type: "yes-no"
#         label: "they had a chance to explain, to the President
#           or next presiding officer or, if they choose,
#           to the members at a specially called meeting"
#         negative: "they had no chance to explain"
#       - id: "asked-about-help"
#         type: "yes-no"
#         label: "they were asked if they need any assistance,
#           and what would help"
#         negative: "nobody asked if they need help"
#     requirements:
#       - id: "had-a-chance-to-explain"
#         condition:
#           match: "all"
#           tests: [{fact: "had-a-chance-to-explain", is: true}]
#         reason: "The member is given a chance to voice an explanation to the
#           President or next presiding officer or, if they choose,
#           to the Garden Membership at a specially called meeting."
#       - id: "asked-about-help"
#         condition:
#           match: "all"
#           tests: [{fact: "asked-about-help", is: true}]
#         reason: "They are asked if they need any assistance,
#           and what form of assistance could help solve the problem."
package handbook.serenity.policies["hearing-a-member"]

import rego.v1

# METADATA
# title: "Hearing a member"
# description: >-
#   The garden may decide what comes next for a member with a problem only
#   if all of these are true:
#
#   (a) they had a chance to explain, to the President
#   or next presiding officer or, if they choose,
#   to the members at a specially called meeting;
#
#   (b) they were asked if they need any assistance, and what would help.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "grievances"
#   facts:
#     - "had-a-chance-to-explain"
#     - "asked-about-help"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# had-a-chance-to-explain: whether they had a chance to explain,
# to the President or next presiding officer or, if they choose,
# to the members at a specially called meeting; true or false
# asked-about-help: whether they were asked if they need any assistance,
# and what would help; true or false
told_fact("had-a-chance-to-explain") := input.facts["had-a-chance-to-explain"] if {
	is_boolean(input.facts["had-a-chance-to-explain"])
}

told_fact("asked-about-help") := input.facts["asked-about-help"] if is_boolean(input.facts["asked-about-help"])

fact_pairs contains [id, value] if {
	some id in ["had-a-chance-to-explain", "asked-about-help"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["had-a-chance-to-explain", "asked-about-help"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they had a chance to explain, to the President
#     or next presiding officer or, if they choose,
#     to the members at a specially called meeting
met contains "had-a-chance-to-explain" if facts["had-a-chance-to-explain"] == true

# (b) they were asked if they need any assistance, and what would help
met contains "asked-about-help" if facts["asked-about-help"] == true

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
#     "had-a-chance-to-explain": "The member is given a chance to voice an
#       explanation to the President or next presiding officer or,
#       if they choose, to the Garden Membership at a specially called meeting."
#     "asked-about-help": "They are asked if they need any assistance,
#       and what form of assistance could help solve the problem."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
