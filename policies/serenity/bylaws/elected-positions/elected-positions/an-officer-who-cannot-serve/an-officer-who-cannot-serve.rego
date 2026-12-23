# METADATA
# title: "An officer who cannot serve"
# description: "An officer is held to the same fair process as any member."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#an-officer-who-cannot-serve"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "an-officer-who-cannot-serve"
#     title: "An officer who cannot serve"
#     comments: "file://./comments.md#an-officer-who-cannot-serve"
#     kind: "statement"
#     topic: "officers"
#     standard: "membership.fairgarden.org/policies/removal-procedures"
package handbook.serenity.policies["an-officer-who-cannot-serve"]

import rego.v1

# METADATA
# title: "An officer who cannot serve"
# description: >-
#   If an officer of the Executive Committee is found incapable of performing
#   their duties, the remaining officers follow the grievance procedure in these
#   by-laws to address the problem with that officer.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "officers"
#   standard: "membership.fairgarden.org/policies/removal-procedures"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   If an officer of the Executive Committee is found incapable of performing
#   their duties, the remaining officers follow the grievance procedure in these
#   by-laws to address the problem with that officer.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
