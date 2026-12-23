# METADATA
# title: "Treating everyone fairly"
# description: "The garden is the whole community’s, in all its diversity."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#treating-everyone-fairly"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "treating-everyone-fairly"
#     title: "Treating everyone fairly"
#     comments: "file://./comments.md#treating-everyone-fairly"
#     kind: "permission"
#     topic: "conduct"
#     subject: "A member"
#     verb: "is"
#     action: "treating someone as they should"
#     facts:
#       - id: "protected-grounds"
#         type: "yes-no"
#         label: "it turns on their race, culture, religion, sexual orientation,
#           disability, gender or age"
#         negative: "it turns on none of these"
#     requirements:
#       - id: "no-discrimination"
#         condition:
#           match: "all"
#           tests: [{fact: "protected-grounds", is: false}]
#         reason: "Members are respectful of the diversity of the community,
#           and discriminate against nobody on the basis of race, culture,
#           religion, sexual orientation, disability, gender or age."
#     standard: "membership.fairgarden.org/policies/non-discrimination"
package handbook.serenity.policies["treating-everyone-fairly"]

import rego.v1

# METADATA
# title: "Treating everyone fairly"
# description: >-
#   A member is treating someone as they should only
#   if it turns on none of these.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "protected-grounds"
#   standard: "membership.fairgarden.org/policies/non-discrimination"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# protected-grounds: whether it turns on their race, culture, religion,
# sexual orientation, disability, gender or age; true or false
told_fact("protected-grounds") := input.facts["protected-grounds"] if is_boolean(input.facts["protected-grounds"])

fact_pairs contains ["protected-grounds", value] if value := told_fact("protected-grounds")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["protected-grounds"] if not "protected-grounds" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it turns on none of these
met contains "no-discrimination" if facts["protected-grounds"] == false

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
#     "no-discrimination": "Members are respectful of the diversity of the
#       community, and discriminate against nobody on the basis of race,
#       culture, religion, sexual orientation, disability, gender or age."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
