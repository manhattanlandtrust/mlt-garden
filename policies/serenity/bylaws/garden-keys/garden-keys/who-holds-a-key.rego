# METADATA
# title: "Who holds a key"
# description: >-
#   A key is a member’s right, and a volunteer’s by the garden’s leave.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-holds-a-key"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "who-holds-a-key"
#     title: "Who holds a key"
#     comments: "file://./comments.md#who-holds-a-key"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Someone"
#     action: "hold a key to the garden"
#     facts:
#       - id: "kind"
#         type: "choice"
#         label: "the kind of member they are"
#         choices:
#           - {id: "member", label: "a garden member"}
#           - {id: "volunteer", label: "a volunteer"}
#           - {id: "visitor", label: "a visitor"}
#       - id: "group-agreed"
#         type: "yes-no"
#         label: "the garden group agreed they may have one"
#         negative: "the garden group has not agreed"
#     requirements:
#       - id: "member"
#         condition: {match: "all", tests: [{fact: "kind", among: ["member"]}]}
#         unless: {match: "all", tests: [{fact: "group-agreed", is: true}]}
#         reason: "Anyone who is a garden member has a right to a key;
#           a volunteer only at the discretion of the garden group."
#     standard: "operations.fairgarden.org/policies/key-holding"
package handbook.serenity.policies["who-holds-a-key"]

import rego.v1

# METADATA
# title: "Who holds a key"
# description: >-
#   Someone may hold a key to the garden only if the kind of member they are is
#   a garden member, unless the garden group agreed they may have one.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "kind"
#     - "group-agreed"
#   standard: "operations.fairgarden.org/policies/key-holding"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# kind: the kind of member they are; one of member, volunteer, visitor
# group-agreed: whether the garden group agreed they may have one; true or false
told_fact("kind") := input.facts.kind if {
	is_string(input.facts.kind)
	input.facts.kind in {"member", "volunteer", "visitor"}
}

told_fact("group-agreed") := input.facts["group-agreed"] if is_boolean(input.facts["group-agreed"])

fact_pairs contains [id, value] if {
	some id in ["kind", "group-agreed"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["kind", "group-agreed"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the kind of member they are is a garden member,
#     unless the garden group agreed they may have one
met contains "member" if facts.kind == "member"

# When (a) is not asked.
waived contains "member" if facts["group-agreed"] == true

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
#     member: "Anyone who is a garden member has a right to a key;
#       a volunteer only at the discretion of the garden group."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
