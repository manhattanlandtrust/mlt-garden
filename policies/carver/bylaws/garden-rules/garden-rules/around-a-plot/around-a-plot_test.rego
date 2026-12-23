# The examples of Around a plot, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook.carver.tests["around-a-plot_test"]

import data.handbook.carver.policies["around-a-plot"] as policy
import rego.v1

# Example: Pots stacked, the path swept, weeds in the compost
# The area around their plot is neat and free of hazards, as containers, pots,
# weeds, tools or other equipment, the surrounding areas
# and pathways are free of debris and excessive weeds,
# and its plant material goes to the designated compost areas.
# The answer should be yes.

# METADATA
# title: "Pots stacked, the path swept, weeds in the compost"
# custom:
#   example:
#     id: "all-well"
#     title: "Pots stacked, the path swept, weeds in the compost"
#     facts: {"kept-neat": true, "paths-clear": true, "plants-composted": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"kept-neat": true,
		"paths-clear": true,
		"plants-composted": true,
	}}
	answer.allow == true
}

# Example: Pots and a rake left on the path
# Something is left lying around it, the surrounding areas
# and pathways are free of debris and excessive weeds,
# and its plant material goes to the designated compost areas.
# The answer should be no, because of (a).

# METADATA
# title: "Pots and a rake left on the path"
# custom:
#   example:
#     id: "not-kept-neat"
#     title: "Pots and a rake left on the path"
#     facts: {"kept-neat": false, "paths-clear": true, "plants-composted": true}
#     expect: {allow: false, because: ["kept-neat"]}
test_not_kept_neat if {
	answer := policy.decision with input as {"facts": {
		"kept-neat": false,
		"paths-clear": true,
		"plants-composted": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"kept-neat"}
}

# Example: Weeds over the path
# The area around their plot is neat and free of hazards, as containers, pots,
# weeds, tools or other equipment, they are overgrown, or littered,
# and its plant material goes to the designated compost areas.
# The answer should be no, because of (b).

# METADATA
# title: "Weeds over the path"
# custom:
#   example:
#     id: "not-paths-clear"
#     title: "Weeds over the path"
#     facts: {"kept-neat": true, "paths-clear": false, "plants-composted": true}
#     expect: {allow: false, because: ["paths-clear"]}
test_not_paths_clear if {
	answer := policy.decision with input as {"facts": {
		"kept-neat": true,
		"paths-clear": false,
		"plants-composted": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"paths-clear"}
}

# Example: Tomato vines behind the shed
# The area around their plot is neat and free of hazards, as containers, pots,
# weeds, tools or other equipment, the surrounding areas
# and pathways are free of debris and excessive weeds,
# and its plant material is left elsewhere.
# The answer should be no, because of (c).

# METADATA
# title: "Tomato vines behind the shed"
# custom:
#   example:
#     id: "not-plants-composted"
#     title: "Tomato vines behind the shed"
#     facts: {"kept-neat": true, "paths-clear": true, "plants-composted": false}
#     expect: {allow: false, because: ["plants-composted"]}
test_not_plants_composted if {
	answer := policy.decision with input as {"facts": {
		"kept-neat": true,
		"paths-clear": true,
		"plants-composted": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"plants-composted"}
}
