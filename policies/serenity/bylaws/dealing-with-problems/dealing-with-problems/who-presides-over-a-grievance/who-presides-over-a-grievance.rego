# METADATA
# title: "Who presides over a grievance"
# description: "Nobody presides over a grievance against themselves."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-presides-over-a-grievance"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "who-presides-over-a-grievance"
#     title: "Who presides over a grievance"
#     comments: "file://./comments.md#who-presides-over-a-grievance"
#     kind: "choice"
#     topic: "grievances"
#     lead: "A grievance procedure is presided over by"
#     facts:
#       - id: "against-the-president"
#         type: "yes-no"
#         label: "the allegation is against the President"
#         negative: "it is against someone else"
#     outcomes:
#       - {id: "president", label: "the President"}
#       - {id: "next", label: "the next presiding officer"}
#     cases:
#       - id: "president"
#         condition:
#           match: "all"
#           tests: [{fact: "against-the-president", is: true}]
#         outcome: "next"
#     otherwise: "president"
#     standard: "membership.fairgarden.org/policies/grievance-presiding"
package handbook.serenity.policies["who-presides-over-a-grievance"]

import rego.v1

# METADATA
# title: "Who presides over a grievance"
# description: >-
#   A grievance procedure is presided over by the first of these that applies:
#
#   (a) the next presiding officer, if the allegation is against the President;
#
#   (b) the President, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "grievances"
#   facts:
#     - "against-the-president"
#   standard: "membership.fairgarden.org/policies/grievance-presiding"
decision := {"outcome": outcome, "label": label, "missing": missing, "authority": authority}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# against-the-president: whether the allegation is against the President;
# true or false
told_fact("against-the-president") := input.facts["against-the-president"] if {
	is_boolean(input.facts["against-the-president"])
}

fact_pairs contains ["against-the-president", value] if value := told_fact("against-the-president")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["against-the-president"] if not "against-the-president" in told

# (a) the next presiding officer, if the allegation is against the President
fits contains "president" if facts["against-the-president"] == true

default first_fit := "president"

# The first case that fits is the answer, and otherwise the last.
first_fit := "next" if {
	"president" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {"president": "the President", "next": "the next presiding officer"}

default authority := null

authority := authorities[outcome]

# The role that has the authority, for each that is one:
# the name it is assigned by. Or the policy that says.
authorities := {"president": "position:president"}

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"who-presides-over-a-grievance": {
		"says": "Who presides over a grievance",
		"outcome": "who-presides-over-a-grievance",
		"label": "whoever “Who presides over a grievance” says",
		"authority": "policy:who-presides-over-a-grievance",
	},
}
