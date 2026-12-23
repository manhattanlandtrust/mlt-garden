# METADATA
# title: "Rejoining after suspension or revocation"
# description: "A suspension ends, and even a revocation can be undone."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#rejoining-after-suspension-or-revocation"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "rejoining-after-suspension"
#     title: "Rejoining after suspension or revocation"
#     comments: "file://./comments.md#rejoining-after-suspension-or-revocation"
#     kind: "permission"
#     topic: "membership"
#     subject: "A suspended or revoked member"
#     action: "rejoin"
#     facts:
#       - id: "next-season"
#         type: "yes-no"
#         label: "the Season Suspension Period has passed"
#         negative: "it has not"
#       - id: "members-voted"
#         type: "yes-no"
#         label: "the membership voted them back in"
#         negative: "it has not"
#       - id: "requirements-met"
#         type: "yes-no"
#         label: "every membership requirement is met"
#         negative: "one is not"
#     requirements:
#       - id: "passed"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "next-season", is: true}
#             - {fact: "members-voted", is: true}
#         reason: "A suspended member rejoins once the Season Suspension Period
#           has passed; a revoked member may be voted back in by the membership.
#           Either is told of the suspension or revocation in writing."
#       - id: "requirements"
#         condition:
#           match: "all"
#           tests: [{fact: "requirements-met", is: true}]
#         unless: {match: "all", tests: [{fact: "members-voted", is: true}]}
#         reason: "With every membership requirement met,
#           unless the membership votes them back in."
#     standard: "membership.fairgarden.org/policies/readmission"
package handbook.carver.policies["rejoining-after-suspension"]

import rego.v1

# METADATA
# title: "Rejoining after suspension or revocation"
# description: >-
#   A suspended or revoked member may rejoin only if all of these are true:
#
#   (a) at least one of these is true:
#         (i) the Season Suspension Period has passed;
#         (ii) the membership voted them back in;
#   (b) every membership requirement is met, unless the membership voted them
#   back in.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "next-season"
#     - "members-voted"
#     - "requirements-met"
#   standard: "membership.fairgarden.org/policies/readmission"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# next-season: whether the Season Suspension Period has passed; true or false
# members-voted: whether the membership voted them back in; true or false
# requirements-met: whether every membership requirement is met; true or false
told_fact("next-season") := input.facts["next-season"] if is_boolean(input.facts["next-season"])

told_fact("members-voted") := input.facts["members-voted"] if is_boolean(input.facts["members-voted"])

told_fact("requirements-met") := input.facts["requirements-met"] if is_boolean(input.facts["requirements-met"])

fact_pairs contains [id, value] if {
	some id in ["next-season", "members-voted", "requirements-met"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["next-season", "members-voted", "requirements-met"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) the Season Suspension Period has passed;
#       (ii) the membership voted them back in
met contains "passed" if facts["next-season"] == true

met contains "passed" if facts["members-voted"] == true

# (b) every membership requirement is met, unless the membership voted them
#     back in
met contains "requirements" if facts["requirements-met"] == true

# When (b) is not asked.
waived contains "requirements" if facts["members-voted"] == true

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
#     passed: "A suspended member rejoins once the Season Suspension Period has
#       passed; a revoked member may be voted back in by the membership.
#       Either is told of the suspension or revocation in writing."
#     requirements: "With every membership requirement met,
#       unless the membership votes them back in."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
