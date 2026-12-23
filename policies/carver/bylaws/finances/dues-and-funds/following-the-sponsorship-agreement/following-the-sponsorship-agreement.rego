# METADATA
# title: "Following the sponsorship agreement"
# description: >-
#   MLT holds the garden’s funds, and oversees their charitable use.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#following-the-sponsorship-agreement"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "following-the-sponsorship-agreement"
#     title: "Following the sponsorship agreement"
#     comments: "file://./comments.md#following-the-sponsorship-agreement"
#     kind: "permission"
#     topic: "money"
#     subject: "What is done with the garden’s funds"
#     verb: "is"
#     action: "as it should be"
#     facts:
#       - id: "follows-the-agreement"
#         type: "yes-no"
#         label: "it follows the Fiscal Sponsorship Agreement with MLT"
#         negative: "it goes against the agreement"
#     requirements:
#       - id: "follows-the-agreement"
#         condition:
#           match: "all"
#           tests: [{fact: "follows-the-agreement", is: true}]
#         reason: "All collection, approval and disbursement of funds follow the
#           Fiscal Sponsorship Agreement with MLT,
#           which governs in any conflict with these bylaws."
package handbook.carver.policies["following-the-sponsorship-agreement"]

import rego.v1

# METADATA
# title: "Following the sponsorship agreement"
# description: >-
#   What is done with the garden’s funds is as it should be only
#   if it follows the Fiscal Sponsorship Agreement with MLT.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "follows-the-agreement"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# follows-the-agreement: whether it follows the Fiscal Sponsorship Agreement
# with MLT; true or false
told_fact("follows-the-agreement") := input.facts["follows-the-agreement"] if {
	is_boolean(input.facts["follows-the-agreement"])
}

fact_pairs contains ["follows-the-agreement", value] if value := told_fact("follows-the-agreement")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["follows-the-agreement"] if not "follows-the-agreement" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it follows the Fiscal Sponsorship Agreement with MLT
met contains "follows-the-agreement" if facts["follows-the-agreement"] == true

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
#     "follows-the-agreement": "All collection, approval
#       and disbursement of funds follow the Fiscal Sponsorship Agreement with
#       MLT, which governs in any conflict with these bylaws."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
