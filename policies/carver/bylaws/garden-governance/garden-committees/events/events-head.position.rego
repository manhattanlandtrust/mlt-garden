# METADATA
# title: "Head of the Events Committee"
# custom:
#   position:
#     id: "events-head"
#     title: "Head of the Events Committee"
#     "on": ["committee:events"]
#     setIn: "bylaws/garden-governance/garden-committees/events"
package handbook.carver.positions["events-head"]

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
