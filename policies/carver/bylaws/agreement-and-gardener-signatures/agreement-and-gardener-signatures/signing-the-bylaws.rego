# METADATA
# title: "Signing the bylaws"
# description: >-
#   The bylaws are the members’ own, made together,
#   and kept where anyone can read them.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#signing-the-bylaws"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "signing-the-bylaws"
#     title: "Signing the bylaws"
#     comments: "file://./comments.md#signing-the-bylaws"
#     kind: "statement"
#     topic: "membership"
#     standard: "membership.fairgarden.org/policies/signatures"
package handbook.carver.policies["signing-the-bylaws"]

import rego.v1

# METADATA
# title: "Signing the bylaws"
# description: >-
#   Members sign these bylaws to show their part in them,
#   and later members to show they have read them and agree to keep them.
#   A printed copy is kept in the toolshed.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "membership"
#   standard: "membership.fairgarden.org/policies/signatures"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Members sign these bylaws to show their part in them,
#   and later members to show they have read them and agree to keep them.
#   A printed copy is kept in the toolshed.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
