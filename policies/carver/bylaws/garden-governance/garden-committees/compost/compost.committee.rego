# METADATA
# title: "Compost Committee"
# custom:
#   committee:
#     id: "compost"
#     name: "Compost Committee"
#     purpose: "The weekly community compost drop-off and the compost shed."
#     head: "compost-head"
#     setIn: "bylaws/garden-governance/garden-committees/compost"
package handbook.carver.committees.compost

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
	"compost-chair": {
		"says": "Chairs the meetings of the Compost Committee",
		"outcome": "compost-head",
		"label": "the Head of the Compost Committee",
		"authority": "position:compost-head",
	},
	"compost-minutes": {
		"says": "Keeps the minutes and records of the Compost Committee",
		"outcome": "compost-head",
		"label": "the Head of the Compost Committee",
		"authority": "position:compost-head",
	},
}
