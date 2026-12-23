# METADATA
# title: "Vice Chair"
# custom:
#   position:
#     id: "vice-chair"
#     title: "Vice Chair"
#     duties: "Stands in for the Chair; oversees the committees;
#       owns volunteer-hour tracking and the open-hours schedule;
#       provides continuity and succession."
#     chosen: "elected"
#     "on": ["officers", "executive"]
#     setIn: "bylaws/garden-governance/garden-leadership/vice-chair"
package handbook.carver.positions["vice-chair"]

import rego.v1

# The position, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.position
}

id := record.id
title := record.title
duties := record.duties
chosen := record.chosen
on := record.on
set_in := record.setIn

# Worked out from it: never read back.

responsibilities := {
	"stands-in-for-the-chair": {
		"says": "Stands in for the Chair",
		"outcome": "vice-chair",
		"label": "the Vice Chair",
		"authority": "position:vice-chair",
	},
	"oversees-the-committees": {
		"says": "Oversees the committees",
		"outcome": "vice-chair",
		"label": "the Vice Chair",
		"authority": "position:vice-chair",
	},
	"owns-volunteer-hour-tracking-and-the-open-hours-sc": {
		"says": "Owns volunteer-hour tracking and the open-hours schedule",
		"outcome": "vice-chair",
		"label": "the Vice Chair",
		"authority": "position:vice-chair",
	},
	"provides-continuity-and-succession": {
		"says": "Provides continuity and succession",
		"outcome": "vice-chair",
		"label": "the Vice Chair",
		"authority": "position:vice-chair",
	},
}
