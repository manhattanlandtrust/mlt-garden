# METADATA
# title: "How serious a violation is"
# description: >-
#   Everyone knows where enforcement starts for each kind of violation.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#how-serious-a-violation-is"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "how-serious-it-is"
#     title: "How serious a violation is"
#     comments: "file://./comments.md#how-serious-a-violation-is"
#     kind: "choice"
#     topic: "conduct"
#     lead: "A violation is"
#     facts:
#       - id: "offense"
#         type: "choice"
#         label: "what they did"
#         choices:
#           - id: "breaking-the-rules"
#             label: "breaking these Bylaws, the Garden Rules,
#               or MLT requirements"
#           - id: "prohibited-chemicals"
#             label: "using prohibited chemicals
#               or non-organic methods in a plot"
#           - id: "unauthorized-structures"
#             label: "unauthorized structures or alterations"
#           - id: "sharing-the-combination"
#             label: "duplicating, distributing or sharing the key
#               or lock combination with non-members"
#           - id: "not-in-good-standing"
#             label: "not being a member in good standing"
#           - id: "breaking-the-law"
#             label: "breaking city, state, or federal law"
#           - id: "destruction-or-theft"
#             label: "destroying or stealing garden property, plants, tools,
#               furniture, plots, or amenities"
#           - id: "disruption"
#             label: "disrupting or abusing the peace
#               and wellbeing of the Garden, its members, or the public,
#               harassment among it"
#           - id: "interference"
#             label: "interfering on purpose with an approved Garden activity
#               or decision"
#           - id: "misusing-reserved-resources"
#             label: "removing or using Garden property, produce, supplies,
#               funds or resources reserved for an approved purpose"
#           - id: "other"
#             label: "something else"
#     outcomes:
#       - {id: "correctable", label: "one corrected from a verbal reminder up"}
#       - {id: "grave", label: "one that starts at a suspension of privileges"}
#       - {id: "unlisted", label: "neither: the bylaws do not list it"}
#     cases:
#       - id: "correctable"
#         condition:
#           match: "all"
#           tests:
#             - fact: "offense"
#               among:
#                 - "breaking-the-rules"
#                 - "prohibited-chemicals"
#                 - "unauthorized-structures"
#                 - "sharing-the-combination"
#                 - "not-in-good-standing"
#         outcome: "correctable"
#       - id: "grave"
#         condition:
#           match: "all"
#           tests:
#             - fact: "offense"
#               among:
#                 - "breaking-the-law"
#                 - "destruction-or-theft"
#                 - "disruption"
#                 - "interference"
#                 - "misusing-reserved-resources"
#         outcome: "grave"
#     otherwise: "unlisted"
#     standard: "membership.fairgarden.org/policies/offense-severity"
package handbook.carver.policies["how-serious-it-is"]

import rego.v1

# METADATA
# title: "How serious a violation is"
# description: >-
#   A violation is the first of these that applies:
#
#   (a) one corrected from a verbal reminder up,
#   if what they did is breaking these Bylaws, the Garden Rules,
#   or MLT requirements, using prohibited chemicals
#   or non-organic methods in a plot, unauthorized structures or alterations,
#   duplicating, distributing or sharing the key
#   or lock combination with non-members, or not being a member in
#   good standing;
#
#   (b) one that starts at a suspension of privileges,
#   if what they did is breaking city, state, or federal law,
#   destroying or stealing garden property, plants, tools, furniture, plots,
#   or amenities, disrupting or abusing the peace and wellbeing of the Garden,
#   its members, or the public, harassment among it,
#   interfering on purpose with an approved Garden activity or decision,
#   or removing or using Garden property, produce, supplies,
#   funds or resources reserved for an approved purpose;
#
#   (c) neither: the bylaws do not list it, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "conduct"
#   facts:
#     - "offense"
#   standard: "membership.fairgarden.org/policies/offense-severity"
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# offense: what they did; one of breaking-the-rules, prohibited-chemicals,
# unauthorized-structures, sharing-the-combination, not-in-good-standing,
# breaking-the-law, destruction-or-theft, disruption, interference,
# misusing-reserved-resources, other
told_fact("offense") := input.facts.offense if {
	is_string(input.facts.offense)
	input.facts.offense in {
		"breaking-the-rules",
		"prohibited-chemicals",
		"unauthorized-structures",
		"sharing-the-combination",
		"not-in-good-standing",
		"breaking-the-law",
		"destruction-or-theft",
		"disruption",
		"interference",
		"misusing-reserved-resources",
		"other",
	}
}

fact_pairs contains ["offense", value] if value := told_fact("offense")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["offense"] if not "offense" in told

# (a) one corrected from a verbal reminder up, if what they did is breaking
#     these Bylaws, the Garden Rules, or MLT requirements,
#     using prohibited chemicals or non-organic methods in a plot,
#     unauthorized structures or alterations, duplicating,
#     distributing or sharing the key or lock combination with non-members,
#     or not being a member in good standing
fits contains "correctable" if {
	facts.offense in {
		"breaking-the-rules",
		"prohibited-chemicals",
		"unauthorized-structures",
		"sharing-the-combination",
		"not-in-good-standing",
	}
}

# (b) one that starts at a suspension of privileges,
#     if what they did is breaking city, state, or federal law,
#     destroying or stealing garden property, plants, tools, furniture, plots,
#     or amenities, disrupting or abusing the peace and wellbeing of the Garden,
#     its members, or the public, harassment among it,
#     interfering on purpose with an approved Garden activity or decision,
#     or removing or using Garden property, produce, supplies,
#     funds or resources reserved for an approved purpose
fits contains "grave" if {
	facts.offense in {
		"breaking-the-law",
		"destruction-or-theft",
		"disruption",
		"interference",
		"misusing-reserved-resources",
	}
}

default first_fit := "unlisted"

# The first case that fits is the answer, and otherwise the last.
first_fit := "correctable" if {
	"correctable" in fits
} else := "grave" if {
	"grave" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {
	"correctable": "one corrected from a verbal reminder up",
	"grave": "one that starts at a suspension of privileges",
	"unlisted": "neither: the bylaws do not list it",
}
