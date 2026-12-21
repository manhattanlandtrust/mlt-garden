# METADATA
# title: "Who may serve as an officer"
# description: "Those who answer for the garden are its members."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-may-serve-as-an-officer"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "who-may-serve"
#     title: "Who may serve as an officer"
#     comments: "file://./comments.md#who-may-serve-as-an-officer"
#     kind: "permission"
#     topic: "officers"
#     subject: "Someone"
#     action: "serve as a garden officer"
#     facts:
#       - id: "kind"
#         type: "choice"
#         label: "the kind of member they are"
#         choices:
#           - {id: "member", label: "a garden member"}
#           - {id: "volunteer", label: "a volunteer"}
#           - {id: "visitor", label: "a visitor"}
#     requirements:
#       - id: "member"
#         condition: {match: "all", tests: [{fact: "kind", among: ["member"]}]}
#         reason: "Only garden members; volunteers cannot serve as a
#           garden officer."
#     standard: "membership.fairgarden.org/policies/holding-office"
package handbook.serenity.policies["who-may-serve"]

import rego.v1

# METADATA
# title: "Who may serve as an officer"
# description: >-
#   Someone may serve as a garden officer only if the kind of member they are is
#   a garden member.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "kind"
#   standard: "membership.fairgarden.org/policies/holding-office"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# kind: the kind of member they are; one of member, volunteer, visitor
told_fact("kind") := input.facts.kind if {
	is_string(input.facts.kind)
	input.facts.kind in {"member", "volunteer", "visitor"}
}

fact_pairs contains ["kind", value] if value := told_fact("kind")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["kind"] if not "kind" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the kind of member they are is a garden member
met contains "member" if facts.kind == "member"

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
#     member: "Only garden members; volunteers cannot serve as a
#       garden officer."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
