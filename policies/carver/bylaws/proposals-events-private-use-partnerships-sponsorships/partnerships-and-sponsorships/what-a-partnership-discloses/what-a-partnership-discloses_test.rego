# The examples of What a partnership’s proposal discloses, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["what-a-partnership-discloses_test"]

import data.handbook.carver.policies["what-a-partnership-discloses"] as policy
import rego.v1

# Example: A nursery’s offer of seedlings, all of it written down
# It says the purpose and scope of the relationship, and how long it lasts,
# it says what the organization provides, and what the garden provides
# or commits to in return, it says the financial terms,
# or the exchange of goods or services, it says what signage, branding,
# photography, press or promotion there is, and it says what events,
# garden access or member participation come with it.
# The answer should be yes.

# METADATA
# title: "A nursery’s offer of seedlings, all of it written down"
# custom:
#   example:
#     id: "all-well"
#     title: "A nursery’s offer of seedlings, all of it written down"
#     facts:
#       "purpose-and-scope": true
#       "what-each-side-gives": true
#       "financial-terms": true
#       publicity: true
#       "events-and-access": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"purpose-and-scope": true,
		"what-each-side-gives": true,
		"financial-terms": true,
		"publicity": true,
		"events-and-access": true,
	}}
	answer.allow == true
}

# Example: No word of how long it lasts
# It leaves one out, it says what the organization provides,
# and what the garden provides or commits to in return,
# it says the financial terms, or the exchange of goods or services,
# it says what signage, branding, photography, press or promotion there is,
# and it says what events, garden access or member participation come with it.
# The answer should be no, because of (a).

# METADATA
# title: "No word of how long it lasts"
# custom:
#   example:
#     id: "not-purpose-and-scope"
#     title: "No word of how long it lasts"
#     facts:
#       "purpose-and-scope": false
#       "what-each-side-gives": true
#       "financial-terms": true
#       publicity: true
#       "events-and-access": true
#     expect: {allow: false, because: ["purpose-and-scope"]}
test_not_purpose_and_scope if {
	answer := policy.decision with input as {"facts": {
		"purpose-and-scope": false,
		"what-each-side-gives": true,
		"financial-terms": true,
		"publicity": true,
		"events-and-access": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"purpose-and-scope"}
}

# Example: Soil offered, and nothing on what is asked for it
# It says the purpose and scope of the relationship, and how long it lasts,
# it leaves one out, it says the financial terms,
# or the exchange of goods or services, it says what signage, branding,
# photography, press or promotion there is, and it says what events,
# garden access or member participation come with it.
# The answer should be no, because of (b).

# METADATA
# title: "Soil offered, and nothing on what is asked for it"
# custom:
#   example:
#     id: "not-what-each-side-gives"
#     title: "Soil offered, and nothing on what is asked for it"
#     facts:
#       "purpose-and-scope": true
#       "what-each-side-gives": false
#       "financial-terms": true
#       publicity: true
#       "events-and-access": true
#     expect: {allow: false, because: ["what-each-side-gives"]}
test_not_what_each_side_gives if {
	answer := policy.decision with input as {"facts": {
		"purpose-and-scope": true,
		"what-each-side-gives": false,
		"financial-terms": true,
		"publicity": true,
		"events-and-access": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"what-each-side-gives"}
}

# Example: A sum left for later
# It says the purpose and scope of the relationship, and how long it lasts,
# it says what the organization provides, and what the garden provides
# or commits to in return, it leaves them out, it says what signage, branding,
# photography, press or promotion there is, and it says what events,
# garden access or member participation come with it.
# The answer should be no, because of (c).

# METADATA
# title: "A sum left for later"
# custom:
#   example:
#     id: "not-financial-terms"
#     title: "A sum left for later"
#     facts:
#       "purpose-and-scope": true
#       "what-each-side-gives": true
#       "financial-terms": false
#       publicity: true
#       "events-and-access": true
#     expect: {allow: false, because: ["financial-terms"]}
test_not_financial_terms if {
	answer := policy.decision with input as {"facts": {
		"purpose-and-scope": true,
		"what-each-side-gives": true,
		"financial-terms": false,
		"publicity": true,
		"events-and-access": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"financial-terms"}
}

# Example: A banner nobody mentioned
# It says the purpose and scope of the relationship, and how long it lasts,
# it says what the organization provides, and what the garden provides
# or commits to in return, it says the financial terms,
# or the exchange of goods or services, it leaves that out,
# and it says what events, garden access or member participation come with it.
# The answer should be no, because of (d).

# METADATA
# title: "A banner nobody mentioned"
# custom:
#   example:
#     id: "not-publicity"
#     title: "A banner nobody mentioned"
#     facts:
#       "purpose-and-scope": true
#       "what-each-side-gives": true
#       "financial-terms": true
#       publicity: false
#       "events-and-access": true
#     expect: {allow: false, because: ["publicity"]}
test_not_publicity if {
	answer := policy.decision with input as {"facts": {
		"purpose-and-scope": true,
		"what-each-side-gives": true,
		"financial-terms": true,
		"publicity": false,
		"events-and-access": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"publicity"}
}

# Example: A film crew’s access left unsaid
# It says the purpose and scope of the relationship, and how long it lasts,
# it says what the organization provides, and what the garden provides
# or commits to in return, it says the financial terms,
# or the exchange of goods or services, it says what signage, branding,
# photography, press or promotion there is, and it leaves that out.
# The answer should be no, because of (e).

# METADATA
# title: "A film crew’s access left unsaid"
# custom:
#   example:
#     id: "not-events-and-access"
#     title: "A film crew’s access left unsaid"
#     facts:
#       "purpose-and-scope": true
#       "what-each-side-gives": true
#       "financial-terms": true
#       publicity: true
#       "events-and-access": false
#     expect: {allow: false, because: ["events-and-access"]}
test_not_events_and_access if {
	answer := policy.decision with input as {"facts": {
		"purpose-and-scope": true,
		"what-each-side-gives": true,
		"financial-terms": true,
		"publicity": true,
		"events-and-access": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"events-and-access"}
}
