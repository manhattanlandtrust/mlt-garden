# METADATA
# title: "Head of the Special Projects Committee"
# custom:
#   position:
#     id: "special-projects-head"
#     title: "Head of the Special Projects Committee"
#     "on": ["committee:special-projects"]
#     setIn: "bylaws/garden-governance/garden-committees/special-projects"
package handbook.carver.positions["special-projects-head"]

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
