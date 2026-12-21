# METADATA
# title: "Private use"
# description: >-
#   The garden is the community’s; a private gathering is allowed only as the
#   garden agrees, and never shuts others out.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#private-use"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "private-use"
#     title: "Private use"
#     comments: "file://./comments.md#private-use"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A private gathering, as a birthday party
#       or a personal photo shoot"
#     action: "take place in the garden"
#     facts:
#       - id: "proposal-submitted"
#         type: "yes-no"
#         label: "a proposal for it, as private use, was submitted"
#         negative: "none was"
#       - id: "executive-approved"
#         type: "yes-no"
#         label: "the Executive Committee approved it"
#         negative: "it has not"
#       - id: "promoted-as-official"
#         type: "yes-no"
#         label: "it is promoted as the garden’s own"
#         negative: "it is not"
#     requirements:
#       - id: "approved"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "proposal-submitted", is: true}
#             - {fact: "executive-approved", is: true}
#         reason: "It is proposed through the proposal process,
#           clearly as private use, brought to the membership,
#           and voted on by the Executive Committee."
#       - id: "not-official"
#         condition:
#           match: "all"
#           tests: [{fact: "promoted-as-official", is: false}]
#         reason: "It is never represented or promoted as official
#           garden programming."
#     standard: "operations.fairgarden.org/policies/private-use"
package handbook.carver.policies["private-use"]

import rego.v1

# METADATA
# title: "Private use"
# description: >-
#   A private gathering, as a birthday party or a personal photo shoot may take
#   place in the garden only if all of these are true:
#
#   (a) all of these are true:
#         (i) a proposal for it, as private use, was submitted;
#         (ii) the Executive Committee approved it;
#   (b) it is not.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "proposal-submitted"
#     - "executive-approved"
#     - "promoted-as-official"
#   standard: "operations.fairgarden.org/policies/private-use"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# proposal-submitted: whether a proposal for it, as private use, was submitted;
# true or false
# executive-approved: whether the Executive Committee approved it; true or false
# promoted-as-official: whether it is promoted as the garden’s own;
# true or false
told_fact("proposal-submitted") := input.facts["proposal-submitted"] if is_boolean(input.facts["proposal-submitted"])

told_fact("executive-approved") := input.facts["executive-approved"] if is_boolean(input.facts["executive-approved"])

told_fact("promoted-as-official") := input.facts["promoted-as-official"] if {
	is_boolean(input.facts["promoted-as-official"])
}

fact_pairs contains [id, value] if {
	some id in ["proposal-submitted", "executive-approved", "promoted-as-official"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["proposal-submitted", "executive-approved", "promoted-as-official"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) a proposal for it, as private use, was submitted;
#       (ii) the Executive Committee approved it
met contains "approved" if {
	facts["proposal-submitted"] == true
	facts["executive-approved"] == true
}

# (b) it is not
met contains "not-official" if facts["promoted-as-official"] == false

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
#     approved: "It is proposed through the proposal process,
#       clearly as private use, brought to the membership,
#       and voted on by the Executive Committee."
#     "not-official": "It is never represented or promoted as official
#       garden programming."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
