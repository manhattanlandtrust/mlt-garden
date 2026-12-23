# METADATA
# title: "Finishing probation"
# description: >-
#   Members, and volunteers, are people the garden has seen keep its rules for a
#   while first.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#finishing-probation"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "finishing-probation"
#     title: "Finishing probation"
#     comments: "file://./comments.md#finishing-probation"
#     kind: "permission"
#     topic: "membership"
#     subject: "Someone on probation"
#     action: "be accepted"
#     facts:
#       - id: "joining-as"
#         type: "choice"
#         label: "what they are joining as"
#         choices:
#           - {id: "member", label: "a member"}
#           - {id: "volunteer", label: "a volunteer"}
#       - id: "weeks-on-trial"
#         type: "number"
#         label: "the time since their probation began"
#         unit: "weeks"
#       - id: "kept-the-guidelines"
#         type: "yes-no"
#         label: "they kept the guidelines members keep"
#         negative: "they did not keep them"
#       - id: "members-approved"
#         type: "yes-no"
#         label: "the members voted to accept them"
#         negative: "the members did not vote to accept them"
#     requirements:
#       - id: "long-enough"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "weeks-on-trial", compare: "at-least", to: {number: 6}}
#         unless:
#           match: "all"
#           tests: [{fact: "joining-as", among: ["volunteer"]}]
#         reason: "A prospective member passes a six-week probationary period."
#       - id: "volunteer-long-enough"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "weeks-on-trial", compare: "at-least", to: {number: 3}}
#         unless:
#           match: "all"
#           tests: [{fact: "joining-as", among: ["member"]}]
#         reason: "A volunteer passes a three-week probationary period."
#       - id: "kept-the-rules"
#         condition:
#           match: "all"
#           tests: [{fact: "kept-the-guidelines", is: true}]
#         reason: "Meanwhile they keep the same guidelines as members:
#           they attend meetings, keep the garden and their bed clean,
#           and keep to the by-laws and the Garden Rules."
#       - id: "voted"
#         condition:
#           match: "all"
#           tests: [{fact: "members-approved", is: true}]
#         reason: "The General Membership votes to accept them,
#           at the next scheduled meeting."
#     standard: "membership.fairgarden.org/policies/trial-membership"
package handbook.serenity.policies["finishing-probation"]

import rego.v1

# METADATA
# title: "Finishing probation"
# description: >-
#   Someone on probation may be accepted only if all of these are true:
#
#   (a) the time since their probation began is at least 6 weeks,
#   unless what they are joining as is a volunteer;
#
#   (b) the time since their probation began is at least 3 weeks,
#   unless what they are joining as is a member;
#
#   (c) they kept the guidelines members keep;
#
#   (d) the members voted to accept them.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "joining-as"
#     - "weeks-on-trial"
#     - "kept-the-guidelines"
#     - "members-approved"
#   standard: "membership.fairgarden.org/policies/trial-membership"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# joining-as: what they are joining as; one of member, volunteer
# weeks-on-trial: the time since their probation began; a number of weeks
# kept-the-guidelines: whether they kept the guidelines members keep;
# true or false
# members-approved: whether the members voted to accept them; true or false
told_fact("joining-as") := input.facts["joining-as"] if {
	is_string(input.facts["joining-as"])
	input.facts["joining-as"] in {"member", "volunteer"}
}

told_fact("weeks-on-trial") := input.facts["weeks-on-trial"] if is_number(input.facts["weeks-on-trial"])

told_fact("kept-the-guidelines") := input.facts["kept-the-guidelines"] if is_boolean(input.facts["kept-the-guidelines"])

told_fact("members-approved") := input.facts["members-approved"] if is_boolean(input.facts["members-approved"])

fact_pairs contains [id, value] if {
	some id in ["joining-as", "weeks-on-trial", "kept-the-guidelines", "members-approved"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["joining-as", "weeks-on-trial", "kept-the-guidelines", "members-approved"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time since their probation began is at least 6 weeks,
#     unless what they are joining as is a volunteer
met contains "long-enough" if facts["weeks-on-trial"] >= 6

# (b) the time since their probation began is at least 3 weeks,
#     unless what they are joining as is a member
met contains "volunteer-long-enough" if facts["weeks-on-trial"] >= 3

# (c) they kept the guidelines members keep
met contains "kept-the-rules" if facts["kept-the-guidelines"] == true

# (d) the members voted to accept them
met contains "voted" if facts["members-approved"] == true

# When (a) is not asked.
waived contains "long-enough" if facts["joining-as"] == "volunteer"

# When (b) is not asked.
waived contains "volunteer-long-enough" if facts["joining-as"] == "member"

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
#     "long-enough": "A prospective member passes a six-week
#       probationary period."
#     "volunteer-long-enough": "A volunteer passes a three-week
#       probationary period."
#     "kept-the-rules": "Meanwhile they keep the same guidelines as members:
#       they attend meetings, keep the garden and their bed clean,
#       and keep to the by-laws and the Garden Rules."
#     voted: "The General Membership votes to accept them,
#       at the next scheduled meeting."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
