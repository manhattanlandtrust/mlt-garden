# METADATA
# title: "Secretary"
# custom:
#   position:
#     id: "secretary"
#     title: "Secretary"
#     duties: "Takes and reports the minutes at garden meetings;
#       informs members of upcoming events; keeps a log of the membership
#       and their contact information; handles all written correspondence."
#     chosen: "elected"
#     "on": ["officers", "executive"]
#     setIn: "bylaws/elected-positions/secretary"
package handbook.serenity.positions.secretary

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
	"takes-and-reports-the-minutes-at-garden-meetings": {
		"says": "Takes and reports the minutes at garden meetings",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"informs-members-of-upcoming-events": {
		"says": "Informs members of upcoming events",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"keeps-a-log-of-the-membership-and-their-contact-in": {
		"says": "Keeps a log of the membership and their contact information",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"handles-all-written-correspondence": {
		"says": "Handles all written correspondence",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
}
