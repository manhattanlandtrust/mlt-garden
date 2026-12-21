# METADATA
# title: "The committees"
# description: "Everyone knows what each committee does."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-committees"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-committees"
#     title: "The committees"
#     comments: "file://./comments.md#the-committees"
#     kind: "statement"
#     topic: "meetings"
#     terms:
#       - id: "committees"
#         label: "The committees"
#         type: "list"
#         value:
#           - id: "operations-and-maintenance"
#             label: "Operations and Maintenance, for planting,
#               appearance and repairs"
#           - id: "special-projects"
#             label: "Special Projects, for new construction and initiatives,
#               which need MLT’s approval"
#           - id: "events"
#             label: "Events, for planning and holding community events"
#           - id: "membership"
#             label: "Membership, for recruiting new members
#               and tracking contributions"
#           - id: "compost"
#             label: "Compost, for the weekly community drop-off
#               and the compost shed"
#     standard: "procedure.fairgarden.org/policies/committees"
package handbook.carver.policies["the-committees"]

import rego.v1

# METADATA
# title: "The committees"
# description: >-
#   The garden organizes its maintenance through five committees:
#   Operations and Maintenance, for planting, appearance and repairs;
#   Special Projects, for new construction and initiatives,
#   which need MLT’s approval; Events, for planning
#   and holding community events; Membership, for recruiting new members
#   and tracking contributions; and Compost, for the weekly community drop-off
#   and the compost shed. Each may set its own meetings and requirements,
#   as its head decides.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "meetings"
#   terms:
#     - "committees"
#   standard: "procedure.fairgarden.org/policies/committees"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The garden organizes its maintenance through five committees:
#   Operations and Maintenance, for planting, appearance and repairs;
#   Special Projects, for new construction and initiatives,
#   which need MLT’s approval; Events, for planning
#   and holding community events; Membership, for recruiting new members
#   and tracking contributions; and Compost, for the weekly community drop-off
#   and the compost shed. Each may set its own meetings and requirements,
#   as its head decides.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# The committees
	"committees": ["operations-and-maintenance", "special-projects", "events", "membership", "compost"],
}
