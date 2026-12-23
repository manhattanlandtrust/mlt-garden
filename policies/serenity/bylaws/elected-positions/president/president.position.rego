# METADATA
# title: "President"
# custom:
#   position:
#     id: "president"
#     title: "President"
#     duties: "Chairs meetings and facilitates discussion;
#       keeps in mind the general needs of the garden
#       and suggests to members how to meet them; fills out grant applications;
#       presides over a grievance procedure."
#     chosen: "elected"
#     "on": ["officers", "executive"]
#     setIn: "bylaws/elected-positions/president"
package handbook.serenity.positions.president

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
	"chairs-meetings-and-facilitates-discussion": {
		"says": "Chairs meetings and facilitates discussion",
		"outcome": "president",
		"label": "the President",
		"authority": "position:president",
	},
	"keeps-in-mind-the-general-needs-of-the-garden-and": {
		"says": "Keeps in mind the general needs of the garden and suggests to members how to meet them",
		"outcome": "president",
		"label": "the President",
		"authority": "position:president",
	},
	"fills-out-grant-applications": {
		"says": "Fills out grant applications",
		"outcome": "president",
		"label": "the President",
		"authority": "position:president",
	},
	"presides-over-a-grievance-procedure": {
		"says": "Presides over a grievance procedure",
		"outcome": "president",
		"label": "the President",
		"authority": "position:president",
	},
}
