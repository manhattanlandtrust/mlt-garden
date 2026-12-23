# METADATA
# title: "Secretary"
# custom:
#   position:
#     id: "secretary"
#     title: "Secretary"
#     duties: "Keeps the minutes, attendance, roster and plot assignments;
#       handles the garden’s email, meeting notices,
#       newsletter and the 14-day notice before a bylaw vote;
#       maintains the bylaws, logs and membership forms,
#       with a printed copy of the bylaws in the toolshed."
#     chosen: "elected"
#     "on": ["officers", "executive"]
#     setIn: "bylaws/garden-governance/garden-leadership/secretary"
package handbook.carver.positions.secretary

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
	"keeps-the-minutes": {
		"says": "Keeps the minutes",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"attendance": {
		"says": "Attendance",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"roster-and-plot-assignments": {
		"says": "Roster and plot assignments",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"handles-the-gardens-email": {
		"says": "Handles the garden’s email",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"meeting-notices": {
		"says": "Meeting notices",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"newsletter-and-the-14-day-notice-before-a-bylaw-vo": {
		"says": "Newsletter and the 14-day notice before a bylaw vote",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"maintains-the-bylaws": {
		"says": "Maintains the bylaws",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"logs-and-membership-forms": {
		"says": "Logs and membership forms",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"with-a-printed-copy-of-the-bylaws-in-the-toolshed": {
		"says": "With a printed copy of the bylaws in the toolshed",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
}
