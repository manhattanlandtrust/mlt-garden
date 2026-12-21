# METADATA
# title: "The leadership’s meetings"
# description: >-
#   The leadership meets in the open, and plans the year with everyone welcome.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-leaderships-meetings"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-leaderships-meetings"
#     title: "The leadership’s meetings"
#     comments: "file://./comments.md#the-leaderships-meetings"
#     kind: "statement"
#     topic: "meetings"
#     terms:
#       - id: "leadership-meetings"
#         label: "The leadership’s meetings, every other month in the summer"
#         type: "schedule"
#         value:
#           every: 2
#           unit: "month"
#           months:
#             - "april"
#             - "may"
#             - "june"
#             - "july"
#             - "august"
#             - "september"
#             - "october"
#             - "november"
#     standard: "meetings.fairgarden.org/policies/executive-meetings"
package handbook.carver.policies["the-leaderships-meetings"]

import rego.v1

# METADATA
# title: "The leadership’s meetings"
# description: >-
#   Garden Leadership meets every 2 months from April to November in the summer
#   season, and as needed in the winter. At or beside the annual membership
#   meeting, where officers are elected, it reviews the past season
#   and sets the coming year’s priorities and budget. All members may attend.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "meetings"
#   terms:
#     - "leadership-meetings"
#   standard: "meetings.fairgarden.org/policies/executive-meetings"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Garden Leadership meets every 2 months from April to November in the summer
#   season, and as needed in the winter. At or beside the annual membership
#   meeting, where officers are elected, it reviews the past season
#   and sets the coming year’s priorities and budget. All members may attend.
statement := said.description if said := rego.metadata.rule()

# What it settles.
# METADATA
# custom:
#   terms:
#     "leadership-meetings":
#       every: 2
#       unit: "month"
#       months:
#         - "april"
#         - "may"
#         - "june"
#         - "july"
#         - "august"
#         - "september"
#         - "october"
#         - "november"
terms := said.custom.terms if said := rego.metadata.rule()
