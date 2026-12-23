# METADATA
# title: "Special Projects Committee"
# custom:
#   committee:
#     id: "special-projects"
#     name: "Special Projects Committee"
#     purpose: "New construction and initiatives, which need MLT’s approval;
#       approves partnerships with the Executive Committee."
#     head: "special-projects-head"
#     setIn: "bylaws/garden-governance/garden-committees/special-projects"
package handbook.carver.committees["special-projects"]

import rego.v1

# The committee, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.committee
}

id := record.id
name := record.name
purpose := record.purpose
head := record.head
set_in := record.setIn

# Worked out from it: never read back.

responsibilities := {
	"special-projects-chair": {
		"says": "Chairs the meetings of the Special Projects Committee",
		"outcome": "special-projects-head",
		"label": "the Head of the Special Projects Committee",
		"authority": "position:special-projects-head",
	},
	"special-projects-minutes": {
		"says": "Keeps the minutes and records of the Special Projects Committee",
		"outcome": "special-projects-head",
		"label": "the Head of the Special Projects Committee",
		"authority": "position:special-projects-head",
	},
}
