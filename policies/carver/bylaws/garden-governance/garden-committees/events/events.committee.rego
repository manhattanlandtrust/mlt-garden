# METADATA
# title: "Events Committee"
# custom:
#   committee:
#     id: "events"
#     name: "Events Committee"
#     purpose: "Planning and holding community events."
#     head: "events-head"
#     setIn: "bylaws/garden-governance/garden-committees/events"
package handbook.carver.committees.events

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
	"events-chair": {
		"says": "Chairs the meetings of the Events Committee",
		"outcome": "events-head",
		"label": "the Head of the Events Committee",
		"authority": "position:events-head",
	},
	"events-minutes": {
		"says": "Keeps the minutes and records of the Events Committee",
		"outcome": "events-head",
		"label": "the Head of the Events Committee",
		"authority": "position:events-head",
	},
}
