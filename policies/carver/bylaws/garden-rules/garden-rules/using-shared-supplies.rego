# METADATA
# title: "Using shared supplies"
# description: >-
#   What is set aside for a project, or belongs to a partner, stays where it is.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#using-shared-supplies"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "using-shared-supplies"
#     title: "Using shared supplies"
#     comments: "file://./comments.md#using-shared-supplies"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Garden supplies"
#     action: "be used by a member"
#     facts:
#       - id: "supply"
#         type: "choice"
#         label: "what they use"
#         choices:
#           - {id: "tools", label: "tools"}
#           - {id: "soil", label: "soil"}
#           - {id: "other", label: "mulch, plants or other supplies"}
#       - id: "written-permission"
#         type: "yes-no"
#         label: "Garden Management gave written permission"
#         negative: "it did not"
#     requirements:
#       - id: "tools-and-soil"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "supply", among: ["tools", "soil"]}
#             - {fact: "written-permission", is: true}
#         reason: "Tools and soil are the only commonly shared things;
#           mulch, plants and other supplies need prior written permission from
#           Garden Management. Taking them without it results in revocation of
#           membership for the season."
#     standard: "operations.fairgarden.org/policies/shared-supplies"
package handbook.carver.policies["using-shared-supplies"]

import rego.v1

# METADATA
# title: "Using shared supplies"
# description: >-
#   Garden supplies may be used by a member only
#   if at least one of these is true:
#     (i) what they use is tools or soil;
#     (ii) Garden Management gave written permission.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "supply"
#     - "written-permission"
#   standard: "operations.fairgarden.org/policies/shared-supplies"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# supply: what they use; one of tools, soil, other
# written-permission: whether Garden Management gave written permission;
# true or false
told_fact("supply") := input.facts.supply if {
	is_string(input.facts.supply)
	input.facts.supply in {"tools", "soil", "other"}
}

told_fact("written-permission") := input.facts["written-permission"] if is_boolean(input.facts["written-permission"])

fact_pairs contains [id, value] if {
	some id in ["supply", "written-permission"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["supply", "written-permission"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) what they use is tools or soil;
#       (ii) Garden Management gave written permission
met contains "tools-and-soil" if facts.supply in {"tools", "soil"}

met contains "tools-and-soil" if facts["written-permission"] == true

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
#     "tools-and-soil": "Tools and soil are the only commonly shared things;
#       mulch, plants and other supplies need prior written permission from
#       Garden Management. Taking them without it results in revocation of
#       membership for the season."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
