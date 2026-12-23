# METADATA
# title: "What a partnership’s proposal discloses"
# description: >-
#   Both committees, and the members, know what a partner gives,
#   and what it asks.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#what-a-partnerships-proposal-discloses"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "what-a-partnership-discloses"
#     title: "What a partnership’s proposal discloses"
#     comments: "file://./comments.md#what-a-partnerships-proposal-discloses"
#     kind: "permission"
#     topic: "events"
#     subject: "A partnership or sponsorship proposal"
#     verb: "is"
#     action: "complete"
#     facts:
#       - id: "purpose-and-scope"
#         type: "yes-no"
#         label: "it says the purpose and scope of the relationship,
#           and how long it lasts"
#         negative: "it leaves one out"
#       - id: "what-each-side-gives"
#         type: "yes-no"
#         label: "it says what the organization provides,
#           and what the garden provides or commits to in return"
#         negative: "it leaves one out"
#       - id: "financial-terms"
#         type: "yes-no"
#         label: "it says the financial terms, or the exchange of goods
#           or services"
#         negative: "it leaves them out"
#       - id: "publicity"
#         type: "yes-no"
#         label: "it says what signage, branding, photography,
#           press or promotion there is"
#         negative: "it leaves that out"
#       - id: "events-and-access"
#         type: "yes-no"
#         label: "it says what events, garden access
#           or member participation come with it"
#         negative: "it leaves that out"
#     requirements:
#       - id: "purpose-and-scope"
#         condition:
#           match: "all"
#           tests: [{fact: "purpose-and-scope", is: true}]
#         reason: "It discloses the purpose and scope of the relationship,
#           and its duration."
#       - id: "what-each-side-gives"
#         condition:
#           match: "all"
#           tests: [{fact: "what-each-side-gives", is: true}]
#         reason: "It discloses what the organization proposes to provide,
#           and what the garden would provide or commit to in return."
#       - id: "financial-terms"
#         condition:
#           match: "all"
#           tests: [{fact: "financial-terms", is: true}]
#         reason: "It discloses the financial terms,
#           or the exchange of goods or services."
#       - id: "publicity"
#         condition: {match: "all", tests: [{fact: "publicity", is: true}]}
#         reason: "It discloses any signage, branding, social media,
#           photography, video, press or promotion."
#       - id: "events-and-access"
#         condition:
#           match: "all"
#           tests: [{fact: "events-and-access", is: true}]
#         reason: "It discloses the events, garden access
#           or member participation that come with it."
package handbook.carver.policies["what-a-partnership-discloses"]

import rego.v1

# METADATA
# title: "What a partnership’s proposal discloses"
# description: >-
#   A partnership or sponsorship proposal is complete only
#   if all of these are true:
#
#   (a) it says the purpose and scope of the relationship,
#   and how long it lasts;
#
#   (b) it says what the organization provides, and what the garden provides
#   or commits to in return;
#
#   (c) it says the financial terms, or the exchange of goods or services;
#
#   (d) it says what signage, branding, photography,
#   press or promotion there is;
#
#   (e) it says what events, garden access or member participation come with it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "events"
#   facts:
#     - "purpose-and-scope"
#     - "what-each-side-gives"
#     - "financial-terms"
#     - "publicity"
#     - "events-and-access"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# purpose-and-scope: whether it says the purpose and scope of the relationship,
# and how long it lasts; true or false
# what-each-side-gives: whether it says what the organization provides,
# and what the garden provides or commits to in return; true or false
# financial-terms: whether it says the financial terms,
# or the exchange of goods or services; true or false
# publicity: whether it says what signage, branding, photography,
# press or promotion there is; true or false
# events-and-access: whether it says what events,
# garden access or member participation come with it; true or false
told_fact("purpose-and-scope") := input.facts["purpose-and-scope"] if is_boolean(input.facts["purpose-and-scope"])

told_fact("what-each-side-gives") := input.facts["what-each-side-gives"] if {
	is_boolean(input.facts["what-each-side-gives"])
}

told_fact("financial-terms") := input.facts["financial-terms"] if is_boolean(input.facts["financial-terms"])

told_fact("publicity") := input.facts.publicity if is_boolean(input.facts.publicity)

told_fact("events-and-access") := input.facts["events-and-access"] if is_boolean(input.facts["events-and-access"])

fact_pairs contains [id, value] if {
	some id in ["purpose-and-scope", "what-each-side-gives", "financial-terms", "publicity", "events-and-access"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["purpose-and-scope", "what-each-side-gives", "financial-terms", "publicity", "events-and-access"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it says the purpose and scope of the relationship, and how long it lasts
met contains "purpose-and-scope" if facts["purpose-and-scope"] == true

# (b) it says what the organization provides, and what the garden provides
#     or commits to in return
met contains "what-each-side-gives" if facts["what-each-side-gives"] == true

# (c) it says the financial terms, or the exchange of goods or services
met contains "financial-terms" if facts["financial-terms"] == true

# (d) it says what signage, branding, photography, press or promotion there is
met contains "publicity" if facts.publicity == true

# (e) it says what events, garden access or member participation come with it
met contains "events-and-access" if facts["events-and-access"] == true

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
#     "purpose-and-scope": "It discloses the purpose
#       and scope of the relationship, and its duration."
#     "what-each-side-gives": "It discloses what the organization proposes to
#       provide, and what the garden would provide or commit to in return."
#     "financial-terms": "It discloses the financial terms,
#       or the exchange of goods or services."
#     publicity: "It discloses any signage, branding, social media, photography,
#       video, press or promotion."
#     "events-and-access": "It discloses the events,
#       garden access or member participation that come with it."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
