# METADATA
# title: "Head of the Operations and Maintenance Committee"
# custom:
#   position:
#     id: "operations-and-maintenance-head"
#     title: "Head of the Operations and Maintenance Committee"
#     "on": ["committee:operations-and-maintenance"]
#     setIn: "bylaws/garden-governance/garden-committees/operations-and-maintenance"
package handbook.carver.positions["operations-and-maintenance-head"]

import rego.v1

# The position, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.position
}

id := record.id
title := record.title
on := record.on
set_in := record.setIn
