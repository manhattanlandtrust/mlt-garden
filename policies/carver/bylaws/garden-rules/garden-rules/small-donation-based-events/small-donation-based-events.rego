# METADATA
# title: "Small donation-based events"
# description: "Small gatherings are easy to hold, and keep the garden open."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#small-donation-based-events"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "small-donation-based-events"
#     title: "Small donation-based events"
#     comments: "file://./comments.md#small-donation-based-events"
#     kind: "permission"
#     topic: "events"
#     subject: "A small donation-based event"
#     action: "be held"
#     facts:
#       - id: "rules-followed"
#         type: "yes-no"
#         label: "every garden rule is followed"
#         negative: "one is broken"
#       - id: "space-stays-open"
#         type: "yes-no"
#         label: "the garden stays open to the community"
#         negative: "it is closed for it"
#     requirements:
#       - id: "rules"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "rules-followed", is: true}
#             - {fact: "space-stays-open", is: true}
#         reason: "Free to members, open to non-members, donation-based:
#           every garden rule is followed, no pets, no alcohol,
#           no unattended children, no smoking, and the garden stays open to the
#           community during it."
#     standard: "events.fairgarden.org/policies/small-events"
package handbook.carver.policies["small-donation-based-events"]

import rego.v1

# METADATA
# title: "Small donation-based events"
# description: >-
#   A small donation-based event may be held only if all of these are true:
#     (i) every garden rule is followed;
#     (ii) the garden stays open to the community.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "events"
#   facts:
#     - "rules-followed"
#     - "space-stays-open"
#   standard: "events.fairgarden.org/policies/small-events"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# rules-followed: whether every garden rule is followed; true or false
# space-stays-open: whether the garden stays open to the community;
# true or false
told_fact("rules-followed") := input.facts["rules-followed"] if is_boolean(input.facts["rules-followed"])

told_fact("space-stays-open") := input.facts["space-stays-open"] if is_boolean(input.facts["space-stays-open"])

fact_pairs contains [id, value] if {
	some id in ["rules-followed", "space-stays-open"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["rules-followed", "space-stays-open"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) every garden rule is followed;
#       (ii) the garden stays open to the community
met contains "rules" if {
	facts["rules-followed"] == true
	facts["space-stays-open"] == true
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
#     rules: "Free to members, open to non-members, donation-based:
#       every garden rule is followed, no pets, no alcohol,
#       no unattended children, no smoking, and the garden stays open to the
#       community during it."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
