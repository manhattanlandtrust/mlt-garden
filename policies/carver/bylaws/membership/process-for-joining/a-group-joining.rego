# METADATA
# title: "A group organization joining"
# description: >-
#   An organization can garden here together, through representatives
#   who answer for it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-group-organization-joining"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-group-joining"
#     title: "A group organization joining"
#     comments: "file://./comments.md#a-group-organization-joining"
#     kind: "permission"
#     topic: "membership"
#     subject: "A group organization"
#     action: "become a group member for the season"
#     facts:
#       - id: "representatives"
#         type: "number"
#         label: "the number of its designated representatives"
#       - id: "applicant-hours"
#         type: "number"
#         label: "the volunteer hours it has done"
#         unit: "hours"
#       - id: "joined-a-committee"
#         type: "yes-no"
#         label: "it joined a committee"
#         negative: "it is on no committee"
#       - id: "came-to-a-meeting"
#         type: "yes-no"
#         label: "a representative attended a garden meeting"
#         negative: "none has"
#       - id: "fee-paid"
#         type: "yes-no"
#         label: "it paid the seasonal plot fee"
#         negative: "it has not paid it"
#       - id: "form-completed"
#         type: "yes-no"
#         label: "its representatives completed the form"
#         negative: "they have not"
#       - id: "agreement-signed"
#         type: "yes-no"
#         label: "its representatives agreed to the bylaws and rules"
#         negative: "they have not"
#     requirements:
#       - id: "representatives"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "representatives", compare: "at-least", to: {number: 1}}
#             - {fact: "representatives", compare: "at-most", to: {number: 2}}
#         reason: "It has one or two designated representatives,
#           who agree to the Bylaws and Garden Rules,
#           look after its members’ conduct in the garden,
#           and receive the lock combination."
#       - id: "hours"
#         condition:
#           match: "all"
#           tests:
#             - fact: "applicant-hours"
#               compare: "at-least"
#               to: {number: 1.5}
#         reason: "It completes a total of 90 minutes of volunteer hours."
#       - id: "committee"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "joined-a-committee", is: true}
#             - {fact: "came-to-a-meeting", is: true}
#         reason: "It joins a committee, and at least one representative attends
#           a garden meeting."
#       - id: "fee"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "fee-paid", is: true}
#             - {fact: "form-completed", is: true}
#             - {fact: "agreement-signed", is: true}
#         reason: "It pays the seasonal plot fee,
#           and its representatives complete the membership form
#           and agree to the bylaws and rules."
#     standard: "membership.fairgarden.org/policies/group-membership"
package handbook.carver.policies["a-group-joining"]

import rego.v1

# METADATA
# title: "A group organization joining"
# description: >-
#   A group organization may become a group member for the season only
#   if all of these are true:
#
#   (a) all of these are true:
#         (i) the number of its designated representatives is at least 1;
#         (ii) the number of its designated representatives is at most 2;
#   (b) the volunteer hours it has done is at least 1.5 hours;
#
#   (c) all of these are true:
#         (i) it joined a committee;
#         (ii) a representative attended a garden meeting;
#   (d) all of these are true:
#         (i) it paid the seasonal plot fee;
#         (ii) its representatives completed the form;
#         (iii) its representatives agreed to the bylaws and rules.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "representatives"
#     - "applicant-hours"
#     - "joined-a-committee"
#     - "came-to-a-meeting"
#     - "fee-paid"
#     - "form-completed"
#     - "agreement-signed"
#   standard: "membership.fairgarden.org/policies/group-membership"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# representatives: the number of its designated representatives; a number
# applicant-hours: the volunteer hours it has done; a number of hours
# joined-a-committee: whether it joined a committee; true or false
# came-to-a-meeting: whether a representative attended a garden meeting;
# true or false
# fee-paid: whether it paid the seasonal plot fee; true or false
# form-completed: whether its representatives completed the form; true or false
# agreement-signed: whether its representatives agreed to the bylaws and rules;
# true or false
told_fact("representatives") := input.facts.representatives if is_number(input.facts.representatives)

told_fact("applicant-hours") := input.facts["applicant-hours"] if is_number(input.facts["applicant-hours"])

told_fact("joined-a-committee") := input.facts["joined-a-committee"] if is_boolean(input.facts["joined-a-committee"])

told_fact("came-to-a-meeting") := input.facts["came-to-a-meeting"] if is_boolean(input.facts["came-to-a-meeting"])

told_fact("fee-paid") := input.facts["fee-paid"] if is_boolean(input.facts["fee-paid"])

told_fact("form-completed") := input.facts["form-completed"] if is_boolean(input.facts["form-completed"])

told_fact("agreement-signed") := input.facts["agreement-signed"] if is_boolean(input.facts["agreement-signed"])

fact_pairs contains [id, value] if {
	some id in [
		"representatives",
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
		"representatives",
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

# (a) all of these are true:
#       (i) the number of its designated representatives is at least 1;
#       (ii) the number of its designated representatives is at most 2
met contains "representatives" if {
	facts.representatives >= 1
	facts.representatives <= 2
}

# (b) the volunteer hours it has done is at least 1.5 hours
met contains "hours" if facts["applicant-hours"] >= 1.5

# (c) all of these are true:
#       (i) it joined a committee;
#       (ii) a representative attended a garden meeting
met contains "committee" if {
	facts["joined-a-committee"] == true
	facts["came-to-a-meeting"] == true
}

# (d) all of these are true:
#       (i) it paid the seasonal plot fee;
#       (ii) its representatives completed the form;
#       (iii) its representatives agreed to the bylaws and rules
met contains "fee" if {
	facts["fee-paid"] == true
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
#     representatives: "It has one or two designated representatives,
#       who agree to the Bylaws and Garden Rules,
#       look after its members’ conduct in the garden,
#       and receive the lock combination."
#     hours: "It completes a total of 90 minutes of volunteer hours."
#     committee: "It joins a committee, and at least one representative attends
#       a garden meeting."
#     fee: "It pays the seasonal plot fee, and its representatives complete the
#       membership form and agree to the bylaws and rules."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
