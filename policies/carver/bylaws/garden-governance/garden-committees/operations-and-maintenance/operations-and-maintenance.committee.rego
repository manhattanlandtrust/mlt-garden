# METADATA
# title: "Operations and Maintenance Committee"
# custom:
#   committee:
#     id: "operations-and-maintenance"
#     name: "Operations and Maintenance Committee"
#     purpose: "Planting, appearance, and repairs."
#     head: "operations-and-maintenance-head"
#     setIn: "bylaws/garden-governance/garden-committees/operations-and-maintenance"
package handbook.carver.committees["operations-and-maintenance"]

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
	"operations-and-maintenance-chair": {
		"says": "Chairs the meetings of the Operations and Maintenance Committee",
		"outcome": "operations-and-maintenance-head",
		"label": "the Head of the Operations and Maintenance Committee",
		"authority": "position:operations-and-maintenance-head",
	},
	"operations-and-maintenance-minutes": {
		"says": "Keeps the minutes and records of the Operations and Maintenance Committee",
		"outcome": "operations-and-maintenance-head",
		"label": "the Head of the Operations and Maintenance Committee",
		"authority": "position:operations-and-maintenance-head",
	},
}
