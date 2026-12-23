# METADATA
# title: "Booking the picnic areas and grills"
# description: >-
#   The picnic areas and grills are free to every member, in turn,
#   and left clean.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#booking-the-picnic-areas-and-grills"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "booking-the-grills"
#     title: "Booking the picnic areas and grills"
#     comments: "file://./comments.md#booking-the-picnic-areas-and-grills"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A member"
#     action: "use a picnic area or grill"
#     facts:
#       - id: "space-free"
#         type: "yes-no"
#         label: "they reserved it, and it was confirmed"
#         negative: "they did not reserve it"
#       - id: "will-clean-up"
#         type: "yes-no"
#         label: "they cleaned up, and took the trash and food out"
#         negative: "they left it"
#     requirements:
#       - id: "reserved"
#         condition: {match: "all", tests: [{fact: "space-free", is: true}]}
#         reason: "By reservation only, first come, first served:
#           emailing the garden ahead with the date, time,
#           number of people and whether food will be served,
#           and receiving a confirmation."
#       - id: "clean"
#         condition: {match: "all", tests: [{fact: "will-clean-up", is: true}]}
#         reason: "They clean the grills and picnic space after use,
#           wash the utensils, and take all trash out of the garden;
#           no outside food stays in the garden."
#     standard: "operations.fairgarden.org/policies/space-booking"
package handbook.carver.policies["booking-the-grills"]

import rego.v1

# METADATA
# title: "Booking the picnic areas and grills"
# description: >-
#   A member may use a picnic area or grill only if all of these are true:
#
#   (a) they reserved it, and it was confirmed;
#
#   (b) they cleaned up, and took the trash and food out.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "space-free"
#     - "will-clean-up"
#   standard: "operations.fairgarden.org/policies/space-booking"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# space-free: whether they reserved it, and it was confirmed; true or false
# will-clean-up: whether they cleaned up, and took the trash and food out;
# true or false
told_fact("space-free") := input.facts["space-free"] if is_boolean(input.facts["space-free"])

told_fact("will-clean-up") := input.facts["will-clean-up"] if is_boolean(input.facts["will-clean-up"])

fact_pairs contains [id, value] if {
	some id in ["space-free", "will-clean-up"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["space-free", "will-clean-up"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they reserved it, and it was confirmed
met contains "reserved" if facts["space-free"] == true

# (b) they cleaned up, and took the trash and food out
met contains "clean" if facts["will-clean-up"] == true

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     reserved: "By reservation only, first come, first served:
#       emailing the garden ahead with the date, time,
#       number of people and whether food will be served,
#       and receiving a confirmation."
#     clean: "They clean the grills and picnic space after use,
#       wash the utensils, and take all trash out of the garden;
#       no outside food stays in the garden."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
