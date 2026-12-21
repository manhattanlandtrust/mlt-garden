# METADATA
# title: "Who may vote"
# description: >-
#   Those who have finished joining decide; newer members are heard.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-may-vote"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "who-may-vote"
#     title: "Who may vote"
#     comments: "file://./comments.md#who-may-vote"
#     kind: "permission"
#     topic: "voting"
#     subject: "A member"
#     action: "vote"
#     facts:
#       - id: "voting-member"
#         type: "yes-no"
#         label: "they completed every joining requirement"
#         negative: "they are still a New Member"
#       - id: "in-good-standing"
#         type: "yes-no"
#         label: "they are in good standing"
#         negative: "they are not"
#     requirements:
#       - id: "full"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "voting-member", is: true}
#             - {fact: "in-good-standing", is: true}
#         reason: "Only Full Members in good standing, each with one vote:
#           a member becomes one once they have completed every joining
#           requirement, and is a New Member until then."
#     standard: "membership.fairgarden.org/policies/voting"
package handbook.carver.policies["who-may-vote"]

import rego.v1

# METADATA
# title: "Who may vote"
# description: >-
#   A member may vote only if all of these are true:
#     (i) they completed every joining requirement;
#     (ii) they are in good standing.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "voting"
#   facts:
#     - "voting-member"
#     - "in-good-standing"
#   standard: "membership.fairgarden.org/policies/voting"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# voting-member: whether they completed every joining requirement; true or false
# in-good-standing: whether they are in good standing; true or false
told_fact("voting-member") := input.facts["voting-member"] if is_boolean(input.facts["voting-member"])

told_fact("in-good-standing") := input.facts["in-good-standing"] if is_boolean(input.facts["in-good-standing"])

fact_pairs contains [id, value] if {
	some id in ["voting-member", "in-good-standing"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["voting-member", "in-good-standing"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) they completed every joining requirement;
#       (ii) they are in good standing
met contains "full" if {
	facts["voting-member"] == true
	facts["in-good-standing"] == true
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
#     full: "Only Full Members in good standing, each with one vote:
#       a member becomes one once they have completed every joining requirement,
#       and is a New Member until then."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
