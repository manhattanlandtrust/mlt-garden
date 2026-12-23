# The examples of Turning the water off, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["turning-the-water-off_test"]

import data.handbook.carver.policies["turning-the-water-off"] as policy
import rego.v1

# Example: Hose wound, tap checked twice, cans on the rack
# The water is off, and they checked it again, the hose is wound,
# and the watering cans are upside down on the rack.
# The answer should be yes.

# METADATA
# title: "Hose wound, tap checked twice, cans on the rack"
# custom:
#   example:
#     id: "all-well"
#     title: "Hose wound, tap checked twice, cans on the rack"
#     facts: {"water-off": true, "hose-wound": true, "cans-upside-down": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"water-off": true, "hose-wound": true, "cans-upside-down": true}}
	answer.allow == true
}

# Example: The tap left running
# The water is on, or nobody checked, the hose is wound,
# and the watering cans are upside down on the rack.
# The answer should be no, because of (a).

# METADATA
# title: "The tap left running"
# custom:
#   example:
#     id: "not-water-off"
#     title: "The tap left running"
#     facts: {"water-off": false, "hose-wound": true, "cans-upside-down": true}
#     expect: {allow: false, because: ["water-off"]}
test_not_water_off if {
	answer := policy.decision with input as {"facts": {
		"water-off": false,
		"hose-wound": true,
		"cans-upside-down": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"water-off"}
}

# Example: The hose across the path
# The water is off, and they checked it again, the hose is left out,
# and the watering cans are upside down on the rack.
# The answer should be no, because of (b).

# METADATA
# title: "The hose across the path"
# custom:
#   example:
#     id: "not-hose-wound"
#     title: "The hose across the path"
#     facts: {"water-off": true, "hose-wound": false, "cans-upside-down": true}
#     expect: {allow: false, because: ["hose-wound"]}
test_not_hose_wound if {
	answer := policy.decision with input as {"facts": {
		"water-off": true,
		"hose-wound": false,
		"cans-upside-down": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"hose-wound"}
}

# Example: A can of water left by the beds
# The water is off, and they checked it again, the hose is wound,
# and a watering can holds water.
# The answer should be no, because of (c).

# METADATA
# title: "A can of water left by the beds"
# custom:
#   example:
#     id: "not-cans-upside-down"
#     title: "A can of water left by the beds"
#     facts: {"water-off": true, "hose-wound": true, "cans-upside-down": false}
#     expect: {allow: false, because: ["cans-upside-down"]}
test_not_cans_upside_down if {
	answer := policy.decision with input as {"facts": {
		"water-off": true,
		"hose-wound": true,
		"cans-upside-down": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"cans-upside-down"}
}
