# METADATA
# title: "Chair"
# custom:
#   position:
#     id: "chair"
#     title: "Chair"
#     duties: "Is the garden’s main point of contact, representing it to MLT,
#       partners and the public; sets the agenda for
#       and facilitates the monthly meetings; sees the garden meets its
#       obligations; coordinates the committee heads;
#       decides with the leadership what goes to a membership vote,
#       and steps in first on conflicts; reviews the financial records."
#     chosen: "elected"
#     "on": ["officers", "executive"]
#     setIn: "bylaws/garden-governance/garden-leadership/chair"
package handbook.carver.positions.chair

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
	"is-the-gardens-main-point-of-contact": {
		"says": "Is the garden’s main point of contact",
		"outcome": "chair",
		"label": "the Chair",
		"authority": "position:chair",
	},
	"representing-it-to-mlt": {
		"says": "Representing it to MLT",
		"outcome": "chair",
		"label": "the Chair",
		"authority": "position:chair",
	},
	"partners-and-the-public": {
		"says": "Partners and the public",
		"outcome": "chair",
		"label": "the Chair",
		"authority": "position:chair",
	},
	"sets-the-agenda-for-and-facilitates-the-monthly-me": {
		"says": "Sets the agenda for and facilitates the monthly meetings",
		"outcome": "chair",
		"label": "the Chair",
		"authority": "position:chair",
	},
	"sees-the-garden-meets-its-obligations": {
		"says": "Sees the garden meets its obligations",
		"outcome": "chair",
		"label": "the Chair",
		"authority": "position:chair",
	},
	"coordinates-the-committee-heads": {
		"says": "Coordinates the committee heads",
		"outcome": "chair",
		"label": "the Chair",
		"authority": "position:chair",
	},
	"decides-with-the-leadership-what-goes-to-a-members": {
		"says": "Decides with the leadership what goes to a membership vote",
		"outcome": "chair",
		"label": "the Chair",
		"authority": "position:chair",
	},
	"steps-in-first-on-conflicts": {
		"says": "Steps in first on conflicts",
		"outcome": "chair",
		"label": "the Chair",
		"authority": "position:chair",
	},
	"reviews-the-financial-records": {
		"says": "Reviews the financial records",
		"outcome": "chair",
		"label": "the Chair",
		"authority": "position:chair",
	},
}
