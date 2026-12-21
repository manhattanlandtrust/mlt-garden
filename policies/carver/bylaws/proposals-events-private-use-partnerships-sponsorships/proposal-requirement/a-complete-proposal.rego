# METADATA
# title: "A complete proposal"
# description: >-
#   Anything new in the garden is thought through, and the members know of it,
#   before it is organized.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-complete-proposal"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-complete-proposal"
#     title: "A complete proposal"
#     comments: "file://./comments.md#a-complete-proposal"
#     kind: "permission"
#     topic: "events"
#     subject: "A proposal for an event, program, project,
#       partnership or other activity"
#     verb: "is"
#     action: "complete"
#     facts:
#       - id: "describes-the-activity"
#         type: "yes-no"
#         label: "it says what, when, who and how many"
#         negative: "it leaves one out"
#       - id: "says-what-it-uses"
#         type: "yes-no"
#         label: "it says what it uses and costs"
#         negative: "it leaves that out"
#       - id: "says-who-else"
#         type: "yes-no"
#         label: "it names everyone involved, and what they give"
#         negative: "it leaves someone out"
#       - id: "says-what-is-sold"
#         type: "yes-no"
#         label: "it says what is served, sold or collected,
#           and members’ access"
#         negative: "it leaves that out"
#       - id: "lists-approvals"
#         type: "yes-no"
#         label: "it names every approval it needs"
#         negative: "it leaves one out"
#     requirements:
#       - id: "what"
#         condition:
#           match: "all"
#           tests: [{fact: "describes-the-activity", is: true}]
#         reason: "It gives the activity’s description and purpose,
#           its date and times, the member responsible and how to reach them,
#           and the expected attendance."
#       - id: "uses"
#         condition:
#           match: "all"
#           tests: [{fact: "says-what-it-uses", is: true}]
#         reason: "It gives the areas and resources it uses, setup and cleanup,
#           its budget and any request for garden funds,
#           and any amplified sound, entertainment,
#           electricity or equipment it needs."
#       - id: "who-else"
#         condition: {match: "all", tests: [{fact: "says-who-else", is: true}]}
#         reason: "It names any outside organizations, businesses, vendors,
#           sponsors or partners, whether each is for-profit or non-profit,
#           and what they give the garden."
#       - id: "money"
#         condition:
#           match: "all"
#           tests: [{fact: "says-what-is-sold", is: true}]
#         reason: "It says whether food or drink is served or sold,
#           whether anything is sold or donations collected,
#           what access members get free or discounted, and that admissions,
#           tickets and registration fees are not permitted with the garden."
#       - id: "approvals"
#         condition:
#           match: "all"
#           tests: [{fact: "lists-approvals", is: true}]
#         reason: "It names any permits, insurance,
#           licenses or other outside approvals it needs."
#     standard: "events.fairgarden.org/policies/proposal-contents"
package handbook.carver.policies["a-complete-proposal"]

import rego.v1

# METADATA
# title: "A complete proposal"
# description: >-
#   A proposal for an event, program, project, partnership
#   or other activity is complete only if all of these are true:
#
#   (a) it says what, when, who and how many;
#
#   (b) it says what it uses and costs;
#
#   (c) it names everyone involved, and what they give;
#
#   (d) it says what is served, sold or collected, and members’ access;
#
#   (e) it names every approval it needs.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "events"
#   facts:
#     - "describes-the-activity"
#     - "says-what-it-uses"
#     - "says-who-else"
#     - "says-what-is-sold"
#     - "lists-approvals"
#   standard: "events.fairgarden.org/policies/proposal-contents"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# describes-the-activity: whether it says what, when, who and how many;
# true or false
# says-what-it-uses: whether it says what it uses and costs; true or false
# says-who-else: whether it names everyone involved, and what they give;
# true or false
# says-what-is-sold: whether it says what is served, sold or collected,
# and members’ access; true or false
# lists-approvals: whether it names every approval it needs; true or false
told_fact("describes-the-activity") := input.facts["describes-the-activity"] if {
	is_boolean(input.facts["describes-the-activity"])
}

told_fact("says-what-it-uses") := input.facts["says-what-it-uses"] if is_boolean(input.facts["says-what-it-uses"])

told_fact("says-who-else") := input.facts["says-who-else"] if is_boolean(input.facts["says-who-else"])

told_fact("says-what-is-sold") := input.facts["says-what-is-sold"] if is_boolean(input.facts["says-what-is-sold"])

told_fact("lists-approvals") := input.facts["lists-approvals"] if is_boolean(input.facts["lists-approvals"])

fact_pairs contains [id, value] if {
	some id in ["describes-the-activity", "says-what-it-uses", "says-who-else", "says-what-is-sold", "lists-approvals"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["describes-the-activity", "says-what-it-uses", "says-who-else", "says-what-is-sold", "lists-approvals"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it says what, when, who and how many
met contains "what" if facts["describes-the-activity"] == true

# (b) it says what it uses and costs
met contains "uses" if facts["says-what-it-uses"] == true

# (c) it names everyone involved, and what they give
met contains "who-else" if facts["says-who-else"] == true

# (d) it says what is served, sold or collected, and members’ access
met contains "money" if facts["says-what-is-sold"] == true

# (e) it names every approval it needs
met contains "approvals" if facts["lists-approvals"] == true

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
#     what: "It gives the activity’s description and purpose,
#       its date and times, the member responsible and how to reach them,
#       and the expected attendance."
#     uses: "It gives the areas and resources it uses, setup and cleanup,
#       its budget and any request for garden funds, and any amplified sound,
#       entertainment, electricity or equipment it needs."
#     "who-else": "It names any outside organizations, businesses, vendors,
#       sponsors or partners, whether each is for-profit or non-profit,
#       and what they give the garden."
#     money: "It says whether food or drink is served or sold,
#       whether anything is sold or donations collected,
#       what access members get free or discounted, and that admissions,
#       tickets and registration fees are not permitted with the garden."
#     approvals: "It names any permits, insurance,
#       licenses or other outside approvals it needs."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
