# METADATA
# title: "The right to be heard"
# description: >-
#   Nobody is disciplined without being told, heard, and helped first.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-right-to-be-heard"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-right-to-be-heard"
#     title: "The right to be heard"
#     comments: "file://./comments.md#the-right-to-be-heard"
#     kind: "statement"
#     topic: "grievances"
#     standard: "membership.fairgarden.org/policies/due-process"
package handbook.serenity.policies["the-right-to-be-heard"]

import rego.v1

# METADATA
# title: "The right to be heard"
# description: >-
#   A problem in the garden, or with a member, is brought up at a garden
#   meeting, and the President or next presiding officer tells the member of it.
#   The member has a chance to explain, to the President
#   or next presiding officer or, if they choose,
#   to the Garden Membership at a specially called meeting;
#   they are asked whether they need any help to solve the problem,
#   and what help; and the Garden Membership decides on a cure period for them
#   to correct it, depending on what it is.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "grievances"
#   standard: "membership.fairgarden.org/policies/due-process"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   A problem in the garden, or with a member, is brought up at a garden
#   meeting, and the President or next presiding officer tells the member of it.
#   The member has a chance to explain, to the President
#   or next presiding officer or, if they choose,
#   to the Garden Membership at a specially called meeting;
#   they are asked whether they need any help to solve the problem,
#   and what help; and the Garden Membership decides on a cure period for them
#   to correct it, depending on what it is.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
