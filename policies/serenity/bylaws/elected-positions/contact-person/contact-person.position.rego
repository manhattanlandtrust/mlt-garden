# METADATA
# title: "Contact Person"
# custom:
#   position:
#     id: "contact-person"
#     title: "Contact Person"
#     duties: "Serves as the garden’s contact with the greening groups,
#       shares what they say with the members, receives every report of aid from
#       umbrella groups, and reports regularly on the garden’s communications
#       with them."
#     "on": []
#     setIn: "bylaws/elected-positions/contact-person"
package handbook.serenity.positions["contact-person"]

import rego.v1

# The position, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.position
}

id := record.id
title := record.title
duties := record.duties
on := record.on
set_in := record.setIn

# Worked out from it: never read back.

responsibilities := {
	"serves-as-the-gardens-contact-with-the-greening-g": {
		"says": "Serves as the garden’s contact with the greening groups",
		"outcome": "contact-person",
		"label": "the Contact Person",
		"authority": "position:contact-person",
	},
	"shares-what-they-say-with-the-members": {
		"says": "Shares what they say with the members",
		"outcome": "contact-person",
		"label": "the Contact Person",
		"authority": "position:contact-person",
	},
	"receives-every-report-of-aid-from-umbrella-groups": {
		"says": "Receives every report of aid from umbrella groups",
		"outcome": "contact-person",
		"label": "the Contact Person",
		"authority": "position:contact-person",
	},
	"reports-regularly-on-the-gardens-communications-w": {
		"says": "Reports regularly on the garden’s communications with them",
		"outcome": "contact-person",
		"label": "the Contact Person",
		"authority": "position:contact-person",
	},
}
