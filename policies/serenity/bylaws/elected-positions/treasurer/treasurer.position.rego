# METADATA
# title: "Treasurer"
# custom:
#   position:
#     id: "treasurer"
#     title: "Treasurer"
#     duties: "Keeps a record of every financial transaction; collects dues;
#       collects receipts and reimburses members;
#       reports regularly on the garden’s finances;
#       deposits money in the garden’s non-profit account;
#       signs every check with other officers; maintains the account;
#       writes and presents reports when required."
#     chosen: "elected"
#     "on": ["officers", "executive"]
#     setIn: "bylaws/elected-positions/treasurer"
package handbook.serenity.positions.treasurer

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
	"keeps-a-record-of-every-financial-transaction": {
		"says": "Keeps a record of every financial transaction",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
	"collects-dues": {
		"says": "Collects dues",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
	"collects-receipts-and-reimburses-members": {
		"says": "Collects receipts and reimburses members",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
	"reports-regularly-on-the-gardens-finances": {
		"says": "Reports regularly on the garden’s finances",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
	"deposits-money-in-the-gardens-non-profit-account": {
		"says": "Deposits money in the garden’s non-profit account",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
	"signs-every-check-with-other-officers": {
		"says": "Signs every check with other officers",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
	"maintains-the-account": {
		"says": "Maintains the account",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
	"writes-and-presents-reports-when-required": {
		"says": "Writes and presents reports when required",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
}
