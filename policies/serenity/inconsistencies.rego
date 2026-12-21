# METADATA
# title: "Where the documents disagree with themselves, still to be settled"
# custom:
#   inconsistencies:
#     list:
#       - id: "check-signatures"
#         title: "How many sign a check"
#         question: "Does a check take two signatures, or three?"
#         says: "Section 13.5 has the Treasurer sign all checks along with two
#           other officers, which is three signatures,
#           and says there should always be at least two.
#           Section 10.1 requires the signatures of two officers to
#           withdraw money."
#         reading: "Signing a check, and using the account, ask for two.
#           Three could not be had under MLT’s fiscal sponsorship,
#           which has two of a garden’s signers."
#         policies: ["signing-a-check", "using-the-account"]
#       - id: "majority-of-the-membership"
#         title: "A majority of the Garden Membership"
#         question: "Is a decision carried by a majority of everyone in the
#           Garden Membership, or of the votes cast at the meeting?"
#         says: "Section 9.1 says every decision about the garden is decided by
#           a majority vote of the Garden Membership,
#           with a quorum of two thirds of the membership present."
#         reading: "Deciding at a meeting counts a majority of the votes cast."
#         policies: ["deciding-at-a-meeting", "a-quorum-of-the-members"]
#       - id: "amending-the-bylaws"
#         title: "How the bylaws are amended"
#         question: "What does it take to amend the bylaws
#           and the Garden Rules?"
#         says: "Section 9.1 says only that amendment of the By-Laws
#           and Garden Rules will be done as needed."
#         reading: "Amending the bylaws asks what any decision does:
#           a quorum of two thirds, and a majority vote."
#         policies: ["amending-the-bylaws"]
#       - id: "temporary-officer"
#         title: "A temporary officer"
#         question: "Must whoever fills an office
#           until the next term be a member?"
#         says: "Section 13.1 has the members seek out a temporary volunteer to
#           fill an office until the next term. Section 4.1 says volunteers
#           cannot serve as a garden officer."
#         reading: "Filling an office for now does not ask whether they are
#           a member."
#         policies: ["filling-an-office-for-now", "who-may-serve"]
#       - id: "garden-season"
#         title: "The garden season"
#         question: "Which months are the garden season?"
#         says: "Meetings (Section 11.1), clean ups (Section 8.1),
#           dues (Section 10.1) and elections (Section 13.1) all follow the
#           garden season, which the bylaws never define."
#         reading: "The clean up runs April to October,
#           the months MLT’s license asks gardens to be open to the public,
#           until the garden says otherwise."
#         policies: ["keeping-up-the-garden", "holding-the-general-meeting"]
#       - id: "right-to-a-bed"
#         title: "A bed for every member"
#         question: "Does every member have a right to a bed,
#           or do new members wait for one?"
#         says: "Section 3.1 gives every member the right to a garden bed.
#           Section 7.1 keeps a waiting list for new members
#           when there are no beds."
#         reading: "Assigning a bed lets nobody ahead of someone waiting."
#         policies: ["assigning-a-bed", "members-rights"]
#       - id: "probation"
#         title: "Probation, for members and volunteers"
#         question: "Does a volunteer’s probation end in a vote of the
#           membership too, and is it three weeks or six?"
#         says: "Section 4.1 has volunteers go through the same application
#           process as members, with a three-week probation.
#           Section 5.1 has a six-week probation,
#           and a vote of the General Membership before it and after it."
#         reading: "Finishing probation counts three weeks for a volunteer
#           and six for a member, and asks for the final vote of both."
#         policies:
#           - "finishing-probation"
#           - "becoming-a-participant"
#           - "what-volunteers-do"
#       - id: "special-meetings"
#         title: "Calling a special meeting"
#         question: "May a member facing a complaint call a special meeting,
#           and do all the officers have to agree to one, or most?"
#         says: "Section 12.1 lets a member facing a complaint explain
#           themselves to the Garden Membership at a specially called meeting.
#           Section 11.1 calls a special meeting only
#           when the garden officers reach an agreement."
#         reading: "Calling a special meeting asks for the officers’ agreement,
#           as Section 11.1 says."
#         policies: ["calling-a-special-meeting", "the-right-to-be-heard"]
#       - id: "grievance-against-an-officer"
#         title: "A grievance against an officer"
#         question: "Who presides over a complaint about the Treasurer,
#           or another officer who is not the President?"
#         says: "Section 12.1 says that when an allegation is made against an
#           Executive Officer, the next presiding officer presides over
#           the grievance."
#         reading: "Who presides over a grievance has the President preside,
#           unless the President is the one accused."
#         policies: ["who-presides-over-a-grievance"]
#       - id: "terms-and-voting"
#         title: "Officers’ terms, and who votes"
#         question: "Is “term limits … for one year” the length of a term,
#           or a limit of one term; and does every member vote,
#           or only those 18 and older?"
#         says: "Section 13.1 says the term limits for elected positions are for
#           one year. Section 2.1 says one must be 18
#           or older to be a voting member, and Section 3.1 gives every member
#           a vote."
#         reading: "The officers read it as a one-year term;
#           who may vote asks that they be 18 or older."
#         policies: ["the-officers", "who-may-vote", "members-rights"]
package handbook.serenity.inconsistencies

import rego.v1

# The inconsistencies, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.inconsistencies
}

list := record.list
