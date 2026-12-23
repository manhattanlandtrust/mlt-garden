# METADATA
# title: "Treasurer"
# custom:
#   position:
#     id: "treasurer"
#     title: "Treasurer"
#     duties: "Tracks dues, donations and payments;
#       pays recurring bills and handles reimbursements
#       and purchase approvals through MLT; reports income
#       and expenses at meetings; prepares the annual budget;
#       manages grant funds with MLT."
#     chosen: "elected"
#     "on": ["officers", "executive"]
#     setIn: "bylaws/garden-governance/garden-leadership/treasurer"
package handbook.carver.positions.treasurer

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
	"tracks-dues": {
		"says": "Tracks dues",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
	"donations-and-payments": {
		"says": "Donations and payments",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
	"pays-recurring-bills-and-handles-reimbursements-an": {
		"says": "Pays recurring bills and handles reimbursements and purchase approvals through MLT",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
	"reports-income-and-expenses-at-meetings": {
		"says": "Reports income and expenses at meetings",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
	"prepares-the-annual-budget": {
		"says": "Prepares the annual budget",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
	"manages-grant-funds-with-mlt": {
		"says": "Manages grant funds with MLT",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
}
