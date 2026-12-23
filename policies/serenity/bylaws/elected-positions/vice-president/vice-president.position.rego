# METADATA
# title: "Vice-President"
# custom:
#   position:
#     id: "vice-president"
#     title: "Vice-President"
#     duties: "Assists the President, planning meetings
#       and coordinating garden events and activities;
#       presides in the President’s absence; notifies members of scheduled
#       and special meetings; distributes the keys to members;
#       holds a back-up copy of the by-laws."
#     chosen: "elected"
#     "on": ["officers", "executive"]
#     setIn: "bylaws/elected-positions/vice-president"
package handbook.serenity.positions["vice-president"]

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
	"assists-the-president": {
		"says": "Assists the President",
		"outcome": "vice-president",
		"label": "the Vice-President",
		"authority": "position:vice-president",
	},
	"planning-meetings-and-coordinating-garden-events-a": {
		"says": "Planning meetings and coordinating garden events and activities",
		"outcome": "vice-president",
		"label": "the Vice-President",
		"authority": "position:vice-president",
	},
	"presides-in-the-presidents-absence": {
		"says": "Presides in the President’s absence",
		"outcome": "vice-president",
		"label": "the Vice-President",
		"authority": "position:vice-president",
	},
	"notifies-members-of-scheduled-and-special-meetings": {
		"says": "Notifies members of scheduled and special meetings",
		"outcome": "vice-president",
		"label": "the Vice-President",
		"authority": "position:vice-president",
	},
	"distributes-the-keys-to-members": {
		"says": "Distributes the keys to members",
		"outcome": "vice-president",
		"label": "the Vice-President",
		"authority": "position:vice-president",
	},
	"holds-a-back-up-copy-of-the-by-laws": {
		"says": "Holds a back-up copy of the by-laws",
		"outcome": "vice-president",
		"label": "the Vice-President",
		"authority": "position:vice-president",
	},
}
