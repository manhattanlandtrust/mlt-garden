# METADATA
# title: "Pets in the garden"
# description: "Food is grown here, and many plants are poisonous to pets."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#pets-in-the-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "pets-in-the-garden"
#     title: "Pets in the garden"
#     comments: "file://./comments.md#pets-in-the-garden"
#     kind: "permission"
#     topic: "safety"
#     subject: "An animal"
#     action: "be inside the garden"
#     facts:
#       - id: "is-a-pet"
#         type: "yes-no"
#         label: "it is a pet"
#         negative: "it is a service animal, not a pet"
#     requirements:
#       - id: "no-pets"
#         condition: {match: "all", tests: [{fact: "is-a-pet", is: false}]}
#         reason: "No pets inside the garden at any time, members’ or guests’;
#           dogs may be left outside the gates."
#     standard: "operations.fairgarden.org/policies/animals"
package handbook.carver.policies["pets-in-the-garden"]

import rego.v1

# METADATA
# title: "Pets in the garden"
# description: >-
#   An animal may be inside the garden only if it is a service animal,
#   not a pet.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "safety"
#   facts:
#     - "is-a-pet"
#   standard: "operations.fairgarden.org/policies/animals"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# is-a-pet: whether it is a pet; true or false
told_fact("is-a-pet") := input.facts["is-a-pet"] if is_boolean(input.facts["is-a-pet"])

fact_pairs contains ["is-a-pet", value] if value := told_fact("is-a-pet")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["is-a-pet"] if not "is-a-pet" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is a service animal, not a pet
met contains "no-pets" if facts["is-a-pet"] == false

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
#     "no-pets": "No pets inside the garden at any time, members’ or guests’;
#       dogs may be left outside the gates."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
