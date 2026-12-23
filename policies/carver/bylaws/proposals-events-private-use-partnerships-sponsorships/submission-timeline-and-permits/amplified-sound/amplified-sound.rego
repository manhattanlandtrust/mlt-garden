# METADATA
# title: "Amplified sound"
# description: "Events with amplified sound have the city’s permit."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#amplified-sound"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "amplified-sound"
#     title: "Amplified sound"
#     comments: "file://./comments.md#amplified-sound"
#     kind: "permission"
#     topic: "events"
#     subject: "An event using amplified sound"
#     action: "go ahead"
#     facts:
#       - id: "sound-permit"
#         type: "yes-no"
#         label: "it has every permit it needs"
#         negative: "it lacks one"
#     requirements:
#       - id: "permit"
#         condition: {match: "all", tests: [{fact: "sound-permit", is: true}]}
#         reason: "With the City of New York’s permit, where it needs one:
#           the organizer gets every permit and approval,
#           and no event needing one goes ahead without it."
#     standard: "events.fairgarden.org/policies/amplified-sound"
package handbook.carver.policies["amplified-sound"]

import rego.v1

# METADATA
# title: "Amplified sound"
# description: >-
#   An event using amplified sound may go ahead only
#   if it has every permit it needs.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "events"
#   facts:
#     - "sound-permit"
#   standard: "events.fairgarden.org/policies/amplified-sound"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# sound-permit: whether it has every permit it needs; true or false
told_fact("sound-permit") := input.facts["sound-permit"] if is_boolean(input.facts["sound-permit"])

fact_pairs contains ["sound-permit", value] if value := told_fact("sound-permit")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["sound-permit"] if not "sound-permit" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it has every permit it needs
met contains "permit" if facts["sound-permit"] == true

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
#     permit: "With the City of New York’s permit, where it needs one:
#       the organizer gets every permit and approval,
#       and no event needing one goes ahead without it."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
