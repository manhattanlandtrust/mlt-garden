# The examples of The next step of enforcement, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.carver.tests["the-next-step_test"]

import data.handbook.carver.policies["the-next-step"] as policy
import rego.v1

# Example: An untidy path, the first time
# What it is is one the member can correct from a reminder
# and the last step already taken is none yet.
# The answer should be a verbal reminder.

# METADATA
# title: "An untidy path, the first time"
# custom:
#   example:
#     id: "weeds"
#     title: "An untidy path, the first time"
#     facts: {severity: "correctable", "last-step": "none"}
#     expect: {outcome: "reminder"}
test_weeds if {
	answer := policy.decision with input as {"facts": {"severity": "correctable", "last-step": "none"}}
	answer.outcome == "reminder"
}

# Example: Still untidy after a reminder
# What it is is one the member can correct from a reminder
# and the last step already taken is a verbal reminder.
# The answer should be a first written notice from Garden Leadership.

# METADATA
# title: "Still untidy after a reminder"
# custom:
#   example:
#     id: "again"
#     title: "Still untidy after a reminder"
#     facts: {severity: "correctable", "last-step": "reminded"}
#     expect: {outcome: "first-notice"}
test_again if {
	answer := policy.decision with input as {"facts": {"severity": "correctable", "last-step": "reminded"}}
	answer.outcome == "first-notice"
}

# Example: Still untidy after a written notice
# What it is is one the member can correct from a reminder
# and the last step already taken is a first written notice.
# The answer should be a second, final written notice,
# with ten days to remedy it.

# METADATA
# title: "Still untidy after a written notice"
# custom:
#   example:
#     id: "final"
#     title: "Still untidy after a written notice"
#     facts: {severity: "correctable", "last-step": "first-notice"}
#     expect: {outcome: "final-notice"}
test_final if {
	answer := policy.decision with input as {"facts": {"severity": "correctable", "last-step": "first-notice"}}
	answer.outcome == "final-notice"
}

# Example: Ten days after the final notice
# What it is is one the member can correct from a reminder
# and the last step already taken is a final written notice.
# The answer should be a suspension of privileges, by membership vote.

# METADATA
# title: "Ten days after the final notice"
# custom:
#   example:
#     id: "suspend"
#     title: "Ten days after the final notice"
#     facts: {severity: "correctable", "last-step": "final-notice"}
#     expect: {outcome: "suspension"}
test_suspend if {
	answer := policy.decision with input as {"facts": {"severity": "correctable", "last-step": "final-notice"}}
	answer.outcome == "suspension"
}

# Example: Taking the garden’s tools home
# What it is is one that starts at a suspension and the last step already taken
# is none yet.
# The answer should be a suspension of privileges, by membership vote.

# METADATA
# title: "Taking the garden’s tools home"
# custom:
#   example:
#     id: "theft"
#     title: "Taking the garden’s tools home"
#     facts: {severity: "grave", "last-step": "none"}
#     expect: {outcome: "suspension"}
test_theft if {
	answer := policy.decision with input as {"facts": {"severity": "grave", "last-step": "none"}}
	answer.outcome == "suspension"
}

# Example: Harassing a member
# What it is is a serious or unsafe violation and the last step already taken is
# none yet.
# The answer should be immediate suspension, or revocation for the season.

# METADATA
# title: "Harassing a member"
# custom:
#   example:
#     id: "harassment"
#     title: "Harassing a member"
#     facts: {severity: "serious", "last-step": "none"}
#     expect: {outcome: "immediate"}
test_harassment if {
	answer := policy.decision with input as {"facts": {"severity": "serious", "last-step": "none"}}
	answer.outcome == "immediate"
}

# Example: The same again, after a suspension
# What it is is one the member can correct from a reminder
# and the last step already taken is a suspension of privileges.
# The answer should be revocation for the season, without refund,
# by membership vote.

# METADATA
# title: "The same again, after a suspension"
# custom:
#   example:
#     id: "recurs"
#     title: "The same again, after a suspension"
#     facts: {severity: "correctable", "last-step": "suspended"}
#     expect: {outcome: "revocation"}
test_recurs if {
	answer := policy.decision with input as {"facts": {"severity": "correctable", "last-step": "suspended"}}
	answer.outcome == "revocation"
}

# Example: Still unresolved after a season’s revocation
# What it is is one the member can correct from a reminder
# and the last step already taken is revocation for the season.
# The answer should be permanent revocation, without refund, by membership vote.

# METADATA
# title: "Still unresolved after a season’s revocation"
# custom:
#   example:
#     id: "permanent"
#     title: "Still unresolved after a season’s revocation"
#     facts: {severity: "correctable", "last-step": "revoked"}
#     expect: {outcome: "permanent"}
test_permanent if {
	answer := policy.decision with input as {"facts": {"severity": "correctable", "last-step": "revoked"}}
	answer.outcome == "permanent"
}
