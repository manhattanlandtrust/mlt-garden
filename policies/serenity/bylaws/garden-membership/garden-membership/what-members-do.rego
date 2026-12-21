# METADATA
# title: "What members do"
# description: "The garden is everyone’s, and runs on what each member does."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#what-members-do"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "what-members-do"
#     title: "What members do"
#     comments: "file://./comments.md#what-members-do"
#     kind: "statement"
#     topic: "membership"
#     standard: "membership.fairgarden.org/policies/member-responsibilities"
package handbook.serenity.policies["what-members-do"]

import rego.v1

# METADATA
# title: "What members do"
# description: >-
#   Members keep their bed space and the garden clean of trash and debris;
#   help organize and promote garden activities and events,
#   and clean up after a program; take part in keeping the garden open for
#   public access hours; keep the garden safe and secure;
#   are respectful to other members and guests; keep a good working relationship
#   with other members and volunteers; tell a member of the executive committee
#   when they cannot do their duties, and find another member to help out for a
#   while; take part in community organizations that could act as an arm to the
#   garden, as the Community Board and the Precinct Council;
#   and represent the garden at Land Trust meetings.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "membership"
#   standard: "membership.fairgarden.org/policies/member-responsibilities"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Members keep their bed space and the garden clean of trash and debris;
#   help organize and promote garden activities and events,
#   and clean up after a program; take part in keeping the garden open for
#   public access hours; keep the garden safe and secure;
#   are respectful to other members and guests; keep a good working relationship
#   with other members and volunteers; tell a member of the executive committee
#   when they cannot do their duties, and find another member to help out for a
#   while; take part in community organizations that could act as an arm to the
#   garden, as the Community Board and the Precinct Council;
#   and represent the garden at Land Trust meetings.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
