# METADATA
# title: "Who decides what"
# description: >-
#   Everyone knows who decides common matters, and who only recommends.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-decides-what"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "who-decides-what"
#     title: "Who decides what"
#     comments: "file://./comments.md#who-decides-what"
#     kind: "choice"
#     topic: "voting"
#     lead: "It is decided by"
#     facts:
#       - id: "decision-kind"
#         type: "choice"
#         label: "what is being decided"
#         choices:
#           - {id: "new-members", label: "approving new members"}
#           - {id: "plots", label: "assigning garden plots"}
#           - {id: "events", label: "approving event proposals"}
#           - {id: "revocation", label: "revoking membership privileges"}
#           - {id: "purchases", label: "approving purchases with garden funds"}
#           - {id: "emergency", label: "approving emergency expenses"}
#           - {id: "elections", label: "voting members into Garden Leadership"}
#           - {id: "bylaws", label: "amending the bylaws"}
#           - {id: "grants", label: "approving or submitting a grant proposal"}
#           - {id: "partnerships", label: "approving a new outside partnership"}
#           - {id: "other", label: "anything else"}
#     outcomes:
#       - id: "leadership"
#         label: "Garden Leadership"
#         authority: "executive"
#       - id: "membership"
#         label: "the General Membership"
#         authority: "membership"
#       - id: "significant"
#         label: "Garden Leadership, which decides whether it is significant
#           enough for a membership vote"
#     cases:
#       - id: "members"
#         condition:
#           match: "all"
#           tests:
#             - fact: "decision-kind"
#               among: ["revocation", "elections", "bylaws", "partnerships"]
#         outcome: "membership"
#       - id: "leaders"
#         condition:
#           match: "all"
#           tests:
#             - fact: "decision-kind"
#               among:
#                 - "new-members"
#                 - "plots"
#                 - "events"
#                 - "purchases"
#                 - "emergency"
#                 - "grants"
#         outcome: "leadership"
#     otherwise: "significant"
#     standard: "meetings.fairgarden.org/policies/decision-threshold"
package handbook.carver.policies["who-decides-what"]

import rego.v1

# METADATA
# title: "Who decides what"
# description: >-
#   It is decided by the first of these that applies:
#
#   (a) the General Membership, if what is being decided is revoking membership
#   privileges, voting members into Garden Leadership, amending the bylaws,
#   or approving a new outside partnership;
#
#   (b) Garden Leadership, if what is being decided is approving new members,
#   assigning garden plots, approving event proposals,
#   approving purchases with garden funds, approving emergency expenses,
#   or approving or submitting a grant proposal;
#
#   (c) Garden Leadership, which decides whether it is significant enough for a
#   membership vote, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "voting"
#   facts:
#     - "decision-kind"
#   standard: "meetings.fairgarden.org/policies/decision-threshold"
decision := {"outcome": outcome, "label": label, "missing": missing, "authority": authority}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# decision-kind: what is being decided; one of new-members, plots, events,
# revocation, purchases, emergency, elections, bylaws, grants,
# partnerships, other
told_fact("decision-kind") := input.facts["decision-kind"] if {
	is_string(input.facts["decision-kind"])
	input.facts["decision-kind"] in {
		"new-members",
		"plots",
		"events",
		"revocation",
		"purchases",
		"emergency",
		"elections",
		"bylaws",
		"grants",
		"partnerships",
		"other",
	}
}

fact_pairs contains ["decision-kind", value] if value := told_fact("decision-kind")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["decision-kind"] if not "decision-kind" in told

# (a) the General Membership, if what is being decided is revoking membership
#     privileges, voting members into Garden Leadership, amending the bylaws,
#     or approving a new outside partnership
fits contains "members" if facts["decision-kind"] in {"revocation", "elections", "bylaws", "partnerships"}

# (b) Garden Leadership, if what is being decided is approving new members,
#     assigning garden plots, approving event proposals,
#     approving purchases with garden funds, approving emergency expenses,
#     or approving or submitting a grant proposal
fits contains "leaders" if {
	facts["decision-kind"] in {"new-members", "plots", "events", "purchases", "emergency", "grants"}
}

default first_fit := "significant"

# The first case that fits is the answer, and otherwise the last.
first_fit := "membership" if {
	"members" in fits
} else := "leadership" if {
	"leaders" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {
	"leadership": "Garden Leadership",
	"membership": "the General Membership",
	"significant": "Garden Leadership, which decides whether it is significant enough for a membership vote",
}

default authority := null

authority := authorities[outcome]

# The role that has the authority, for each that is one:
# the name it is assigned by. Or the policy that says.
authorities := {"leadership": "executive", "membership": "membership"}
