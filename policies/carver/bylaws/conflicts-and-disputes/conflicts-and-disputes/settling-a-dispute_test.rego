# The examples of Settling a dispute, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.carver.tests["settling-a-dispute_test"]

import data.handbook.carver.policies["settling-a-dispute"] as policy
import rego.v1

# Example: A fresh disagreement over a path
# They have not talked yet and nobody has mediated it.
# The answer should be direct, respectful conversation between them.

# METADATA
# title: "A fresh disagreement over a path"
# custom:
#   example:
#     id: "new"
#     title: "A fresh disagreement over a path"
#     facts: {"talked-in-good-faith": false, mediated: false}
#     expect: {outcome: "talk"}
test_new if {
	answer := policy.decision with input as {"facts": {"talked-in-good-faith": false, "mediated": false}}
	answer.outcome == "talk"
}

# Example: Talked, and still stuck
# They have talked directly and respectfully and nobody has mediated it.
# The answer should be Garden Leadership, for mediation.

# METADATA
# title: "Talked, and still stuck"
# custom:
#   example:
#     id: "stuck"
#     title: "Talked, and still stuck"
#     facts: {"talked-in-good-faith": true, mediated: false}
#     expect: {outcome: "mediation"}
test_stuck if {
	answer := policy.decision with input as {"facts": {"talked-in-good-faith": true, "mediated": false}}
	answer.outcome == "mediation"
}

# Example: Mediated, and still stuck
# They have talked directly and respectfully and Garden Leadership has
# mediated it.
# The answer should be the next membership meeting,
# whose decision they abide by.

# METADATA
# title: "Mediated, and still stuck"
# custom:
#   example:
#     id: "meeting"
#     title: "Mediated, and still stuck"
#     facts: {"talked-in-good-faith": true, mediated: true}
#     expect: {outcome: "meeting"}
test_meeting if {
	answer := policy.decision with input as {"facts": {"talked-in-good-faith": true, "mediated": true}}
	answer.outcome == "meeting"
}
