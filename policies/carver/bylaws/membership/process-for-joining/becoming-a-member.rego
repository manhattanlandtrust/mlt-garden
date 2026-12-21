# METADATA
# title: "Becoming a member"
# description: >-
#   A member has given some time, met the others, and knows the rules,
#   before taking a plot.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#becoming-a-member"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "becoming-a-member"
#     title: "Becoming a member"
#     comments: "file://./comments.md#becoming-a-member"
#     kind: "permission"
#     topic: "membership"
#     subject: "Someone"
#     action: "become an individual member for the season"
#     facts:
#       - id: "applicant-hours"
#         type: "number"
#         label: "the volunteer hours they have done"
#         unit: "hours"
#       - id: "joined-a-committee"
#         type: "yes-no"
#         label: "they joined a committee"
#         negative: "they are on no committee"
#       - id: "came-to-a-meeting"
#         type: "yes-no"
#         label: "they attended a garden meeting"
#         negative: "they have attended none"
#       - id: "fee-paid"
#         type: "yes-no"
#         label: "they paid the seasonal plot fee"
#         negative: "they have not paid it"
#       - id: "form-completed"
#         type: "yes-no"
#         label: "they completed the membership form"
#         negative: "they have not completed it"
#       - id: "agreement-signed"
#         type: "yes-no"
#         label: "they read and agreed to the bylaws and rules"
#         negative: "they have not agreed to them"
#     requirements:
#       - id: "hours"
#         condition:
#           match: "all"
#           tests:
#             - fact: "applicant-hours"
#               compare: "at-least"
#               to: {number: 1.5}
#         reason: "They complete a total of 90 minutes of volunteer hours."
#       - id: "committee"
#         condition:
#           match: "all"
#           tests: [{fact: "joined-a-committee", is: true}]
#         reason: "They join a committee."
#       - id: "meeting"
#         condition:
#           match: "all"
#           tests: [{fact: "came-to-a-meeting", is: true}]
#         reason: "They attend 1 garden meeting."
#       - id: "fee"
#         condition: {match: "all", tests: [{fact: "fee-paid", is: true}]}
#         reason: "They pay the seasonal plot fee."
#       - id: "form"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "form-completed", is: true}
#             - {fact: "agreement-signed", is: true}
#         reason: "They complete the membership form,
#           and read and agree to these Bylaws and Garden Rules."
#     standard: "membership.fairgarden.org/policies/joining"
package handbook.carver.policies["becoming-a-member"]

import rego.v1

# METADATA
# title: "Becoming a member"
# description: >-
#   Someone may become an individual member for the season only
#   if all of these are true:
#
#   (a) the volunteer hours they have done is at least 1.5 hours;
#
#   (b) they joined a committee;
#
#   (c) they attended a garden meeting;
#
#   (d) they paid the seasonal plot fee;
#
#   (e) all of these are true:
#         (i) they completed the membership form;
#         (ii) they read and agreed to the bylaws and rules.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "applicant-hours"
#     - "joined-a-committee"
#     - "came-to-a-meeting"
#     - "fee-paid"
#     - "form-completed"
#     - "agreement-signed"
#   standard: "membership.fairgarden.org/policies/joining"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# applicant-hours: the volunteer hours they have done; a number of hours
# joined-a-committee: whether they joined a committee; true or false
# came-to-a-meeting: whether they attended a garden meeting; true or false
# fee-paid: whether they paid the seasonal plot fee; true or false
# form-completed: whether they completed the membership form; true or false
# agreement-signed: whether they read and agreed to the bylaws and rules;
# true or false
told_fact("applicant-hours") := input.facts["applicant-hours"] if is_number(input.facts["applicant-hours"])

told_fact("joined-a-committee") := input.facts["joined-a-committee"] if is_boolean(input.facts["joined-a-committee"])

told_fact("came-to-a-meeting") := input.facts["came-to-a-meeting"] if is_boolean(input.facts["came-to-a-meeting"])

told_fact("fee-paid") := input.facts["fee-paid"] if is_boolean(input.facts["fee-paid"])

told_fact("form-completed") := input.facts["form-completed"] if is_boolean(input.facts["form-completed"])

told_fact("agreement-signed") := input.facts["agreement-signed"] if is_boolean(input.facts["agreement-signed"])

fact_pairs contains [id, value] if {
	some id in [
		"applicant-hours",
		"joined-a-committee",
		"came-to-a-meeting",
		"fee-paid",
		"form-completed",
		"agreement-signed",
	]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in [
		"applicant-hours",
		"joined-a-committee",
		"came-to-a-meeting",
		"fee-paid",
		"form-completed",
		"agreement-signed",
	]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the volunteer hours they have done is at least 1.5 hours
met contains "hours" if facts["applicant-hours"] >= 1.5

# (b) they joined a committee
met contains "committee" if facts["joined-a-committee"] == true

# (c) they attended a garden meeting
met contains "meeting" if facts["came-to-a-meeting"] == true

# (d) they paid the seasonal plot fee
met contains "fee" if facts["fee-paid"] == true

# (e) all of these are true:
#       (i) they completed the membership form;
#       (ii) they read and agreed to the bylaws and rules
met contains "form" if {
	facts["form-completed"] == true
	facts["agreement-signed"] == true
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
#     hours: "They complete a total of 90 minutes of volunteer hours."
#     committee: "They join a committee."
#     meeting: "They attend 1 garden meeting."
#     fee: "They pay the seasonal plot fee."
#     form: "They complete the membership form, and read
#       and agree to these Bylaws and Garden Rules."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
