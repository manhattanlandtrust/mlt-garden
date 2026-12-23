# METADATA
# title: "Head of the Membership Committee"
# custom:
#   position:
#     id: "membership-head"
#     title: "Head of the Membership Committee"
#     "on": ["committee:membership"]
#     setIn: "bylaws/garden-governance/garden-committees/membership"
package handbook.carver.positions["membership-head"]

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
