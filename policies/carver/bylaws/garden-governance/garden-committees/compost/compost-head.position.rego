# METADATA
# title: "Head of the Compost Committee"
# custom:
#   position:
#     id: "compost-head"
#     title: "Head of the Compost Committee"
#     "on": ["committee:compost"]
#     setIn: "bylaws/garden-governance/garden-committees/compost"
package handbook.carver.positions["compost-head"]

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
