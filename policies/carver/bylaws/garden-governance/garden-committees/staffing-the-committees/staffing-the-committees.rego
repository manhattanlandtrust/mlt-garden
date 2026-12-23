# METADATA
# title: "Staffing the committees"
# description: "The work is shared out, and nobody carries a committee alone."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#staffing-the-committees"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "staffing-the-committees"
#     title: "Staffing the committees"
#     comments: "file://./comments.md#staffing-the-committees"
#     kind: "statement"
#     topic: "meetings"
#     standard: "procedure.fairgarden.org/policies/committee-staffing"
package handbook.carver.policies["staffing-the-committees"]

import rego.v1

# METADATA
# title: "Staffing the committees"
# description: >-
#   Each committee should have enough active members to do its work without
#   overburdening anyone. At the start of each season the garden aims to spread
#   the members not on the Executive Committee across the five committees,
#   about 20% in each; committee heads say what each takes;
#   the Executive Committee may ask more to join one with more work;
#   and no committee is left without enough active members.
#   Committee work, logged, counts toward a member’s volunteer hours.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "meetings"
#   standard: "procedure.fairgarden.org/policies/committee-staffing"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Each committee should have enough active members to do its work without
#   overburdening anyone. At the start of each season the garden aims to spread
#   the members not on the Executive Committee across the five committees,
#   about 20% in each; committee heads say what each takes;
#   the Executive Committee may ask more to join one with more work;
#   and no committee is left without enough active members.
#   Committee work, logged, counts toward a member’s volunteer hours.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
