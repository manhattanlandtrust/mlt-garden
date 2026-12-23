# METADATA
# title: "Membership Committee"
# custom:
#   committee:
#     id: "membership"
#     name: "Membership Committee"
#     purpose: "Recruiting new members and tracking contributions."
#     head: "membership-head"
#     setIn: "bylaws/garden-governance/garden-committees/membership"
package handbook.carver.committees.membership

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
	"membership-chair": {
		"says": "Chairs the meetings of the Membership Committee",
		"outcome": "membership-head",
		"label": "the Head of the Membership Committee",
		"authority": "position:membership-head",
	},
	"membership-minutes": {
		"says": "Keeps the minutes and records of the Membership Committee",
		"outcome": "membership-head",
		"label": "the Head of the Membership Committee",
		"authority": "position:membership-head",
	},
}
