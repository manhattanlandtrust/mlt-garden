# METADATA
# title: "The membership application"
# description: >-
#   Tells the garden who wants to join and what they hope for,
#   and them what the garden asks of its members.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-membership-application"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "membership-application"
#     title: "The membership application"
#     comments: "file://./comments.md#the-membership-application"
#     kind: "statement"
#     topic: "membership"
#     terms:
#       - id: "address"
#         label: "Address"
#         type: "question"
#         value: "address"
#         optional: true
#       - id: "phone"
#         label: "Telephone"
#         type: "question"
#         value: "phone"
#         optional: true
#       - id: "joining-as"
#         label: "Do you want to be a garden member, or a volunteer?"
#         type: "question"
#         value: "one"
#         help: "Volunteers do not have to pay dues,
#           attend meetings or represent the garden,
#           and cannot vote or serve as a garden officer."
#         options:
#           - {id: "a-member", label: "A garden member"}
#           - {id: "a-volunteer", label: "A volunteer"}
#       - id: "eighteen"
#         label: "Are you 18 or older?"
#         type: "question"
#         value: "yes-no"
#         help: "You must be 18 or older to be a voting member in the garden."
#         when: {question: "joining-as", is: ["a-member"]}
#       - id: "gardened-before"
#         label: "Do you have past gardening experience?"
#         type: "question"
#         value: "yes-no"
#         optional: true
#       - id: "past-experience"
#         label: "What is your past garden experience?"
#         type: "question"
#         value: "paragraph"
#         optional: true
#         when: {question: "gardened-before", is: ["yes"]}
#       - id: "hopes"
#         label: "What hopes and wishes do you have about the membership of the
#           community garden?"
#         type: "question"
#         value: "paragraph"
#         optional: true
#       - id: "wants-a-bed"
#         label: "Would you be interested to have a garden bed?"
#         type: "question"
#         value: "yes-no"
#         optional: true
#         help: "Each garden member can occupy one.
#           New members wait on a list if there are no beds available,
#           and volunteers have less priority."
#       - id: "grows"
#         label: "Do you want to grow vegetables, fruits, flowers?"
#         type: "question"
#         value: "several"
#         optional: true
#         options:
#           - {id: "vegetables", label: "Vegetables"}
#           - {id: "fruits", label: "Fruits"}
#           - {id: "flowers", label: "Flowers"}
#       - id: "grows-kinds"
#         label: "What kind are you interested to grow?"
#         type: "question"
#         value: "paragraph"
#         optional: true
#       - id: "neighborhood"
#         label: "What are positive and negative aspects of your neighborhood?"
#         type: "question"
#         value: "paragraph"
#         optional: true
#       - id: "activities"
#         label: "What kind of activities are you most interested in seeing in
#           the community garden?"
#         type: "question"
#         value: "several"
#         optional: true
#         options:
#           - id: "community-social-events"
#             label: "Community, social events"
#           - id: "educational-programming-for-school-groups"
#             label: "Educational programming for school groups"
#           - id: "vegetable-and-fruit-gardening"
#             label: "Vegetable and fruit gardening"
#           - id: "general-garden-caretaking-open-hours"
#             label: "General garden caretaking / open hours"
#       - id: "groups"
#         label: "Are there special groups or community programs
#           that you would like to see working in the community garden?"
#         type: "question"
#         value: "paragraph"
#         optional: true
#       - id: "family"
#         label: "If you are joining as a family
#           and would like to involve your children please put the names
#           and ages of your family members below."
#         type: "question"
#         value: "paragraph"
#         optional: true
#       - id: "childrens-programs"
#         label: "Will you be able to help with children’s programs?"
#         type: "question"
#         value: "yes-no"
#         optional: true
#       - id: "workshops"
#         label: "Will you be able to attend Green Thumb, Green Guerillas,
#           Health Department workshops?"
#         type: "question"
#         value: "yes-no"
#         optional: true
#         help: "That qualifies the garden to receive giveaways of lumber, soil,
#           compost, tools, horticulture support,
#           information on how to handle rodent problems."
#       - id: "maintenance"
#         label: "Will you be physically able to help in the maintenance of
#           the garden?"
#         type: "question"
#         value: "yes-no"
#         optional: true
#         help: "The garden group is responsible for keeping the front of the
#           garden free of litter, snow and ice.
#           Sometimes the gardeners will need to build
#           or fix broken items in the garden."
#       - id: "other-work"
#         label: "Are you more interested in other needed work in the garden
#           like phone calls, keeping contact to The Manhattan Land Trust,
#           Green Thumb, Green Guerillas, or other outside groups?"
#         type: "question"
#         value: "yes-no"
#         optional: true
#       - id: "would-represent"
#         label: "Would you eventually be willing
#           and able to serve in this position?"
#         type: "question"
#         value: "yes-no"
#         optional: true
#         when: {question: "joining-as", is: ["a-member"]}
#       - id: "keeps-the-rules"
#         label: "I will abide by the Garden Rules,
#           the By-Laws and the garden’s License Agreement"
#         type: "question"
#         value: "agree"
#       - id: "photographs"
#         label: "Do you consent to have your or your child’s picture taken?"
#         type: "question"
#         value: "one"
#         help: "If you do not, please inform the photographer at the event
#           that you or your child does not wish to be photographed."
#         options:
#           - id: "yes"
#             label: "I do not mind if my picture or my child’s picture is taken
#               and used to promote MLT gardens"
#           - id: "no"
#             label: "I do not wish my picture or my child’s picture to be taken
#               and used to promote MLT gardens"
#       - id: "supports-the-garden"
#         label: "I have read through this application
#           and agree to support this garden as a member or a volunteer"
#         type: "question"
#         value: "agree"
package handbook.serenity.policies["membership-application"] # regal ignore:file-length

import rego.v1

# METADATA
# title: "The membership application"
# description: >-
#   Please answer the Questions below. This application needs to be completed by
#   new members and volunteers, and will be kept by the garden group.
#
#
#   It will help the group to identify common goals
#   and populations to be served by this community garden.
#
#   - Address (can be left empty)
#
#   - Telephone (can be left empty)
#
#   - Do you want to be a garden member, or a volunteer?
#   (A garden member or A volunteer) Volunteers do not have to pay dues,
#   attend meetings or represent the garden, and cannot vote
#   or serve as a garden officer.
#
#   - Are you 18 or older? (yes or no; asked only after “A garden member” to “Do
#   you want to be a garden member, or a volunteer?”)
#   You must be 18 or older to be a voting member in the garden.
#
#
#   Gardening
#
#   - Do you have past gardening experience? (yes or no; can be left empty)
#
#   - What is your past garden experience? (can be left empty;
#   asked only after “yes” to “Do you have past gardening experience?”)
#
#   - What hopes and wishes do you have about the membership of the community
#   garden? (can be left empty)
#
#   - Would you be interested to have a garden bed?
#   (yes or no; can be left empty) Each garden member can occupy one.
#   New members wait on a list if there are no beds available,
#   and volunteers have less priority.
#
#   - Do you want to grow vegetables, fruits, flowers?
#   (any of Vegetables, Fruits, and Flowers; can be left empty)
#
#   - What kind are you interested to grow? (can be left empty)
#
#
#   The neighborhood and the garden
#
#   - What are positive and negative aspects of your neighborhood?
#   (can be left empty)
#
#   - What kind of activities are you most interested in seeing in the community
#   garden? (any of Community, social events; Educational programming for school
#   groups; Vegetable and fruit gardening; General garden caretaking / open
#   hours; can be left empty)
#
#   - Are there special groups or community programs
#   that you would like to see working in the community garden?
#   (can be left empty)
#
#   - If you are joining as a family and would like to involve your children
#   please put the names and ages of your family members below.
#   (can be left empty)
#
#
#   What you could help with
#
#   - Will you be able to help with children’s programs?
#   (yes or no; can be left empty)
#
#   - Will you be able to attend Green Thumb, Green Guerillas,
#   Health Department workshops? (yes or no; can be left empty) That qualifies
#   the garden to receive giveaways of lumber, soil, compost, tools,
#   horticulture support, information on how to handle rodent problems.
#
#   - Will you be physically able to help in the maintenance of the garden?
#   (yes or no; can be left empty) The garden group is responsible for keeping
#   the front of the garden free of litter, snow and ice.
#   Sometimes the gardeners will need to build or fix broken items in
#   the garden.
#
#   - Are you more interested in other needed work in the garden like phone
#   calls, keeping contact to The Manhattan Land Trust, Green Thumb,
#   Green Guerillas, or other outside groups? (yes or no; can be left empty)
#
#
#   The Manhattan Land Trust
#
#
#   This garden is one of fourteen gardens in the Manhattan Land Trust.
#   Every two years each garden has to sign a License Agreement,
#   pay membership fees to The Manhattan Land Trust of $100 per year,
#   License Agreement sign-up fee of $10, contribute to the Liability Insurance
#   Costs, sign a Fiscal Sponsorship Agreement with MLT
#   and participate in the Annual membership meetings.
#
#
#   Each garden group has to vote on one representative
#   and one alternate as the voting rep to send to the annual meeting.
#   They are the official garden representatives.
#
#   - Would you eventually be willing and able to serve in this position?
#   (yes or no; can be left empty; asked only after “A garden member” to “Do you
#   want to be a garden member, or a volunteer?”)
#
#
#   Garden rules
#
#
#   These are some of the Garden Rules. The rest are in the By-Laws,
#   which the Executive Committee goes over with you.
#
#   - No alcoholic beverages or illicit drugs are allowed in the garden
#
#   - No children are allowed in the garden without adult supervision
#
#   - Gardeners are respectful to each other and to guests of the garden,
#   and bring a problem to a garden meeting
#
#   - The official closing hour for the garden is 9:00 pm,
#   except for garden members
#
#   - Everyone keeps their bed space and the garden clean of trash and debris,
#   and helps clean up at the end of an event
#
#   - Events and parties must be agreed upon by a majority vote of
#   the membership
#
#
#   Will you be able to abide by them?
#
#   - I will abide by the Garden Rules, the By-Laws
#   and the garden’s License Agreement (has to be agreed to)
#
#
#   Photographs
#
#
#   We will be photographing events and workshops at all MLT gardens.
#   We use these pictures to promote The Manhattan Land Trust
#   and get funding to support our garden mission.
#
#   - Do you consent to have your or your child’s picture taken?
#   (I do not mind if my picture or my child’s picture is taken
#   and used to promote MLT gardens or I do not wish my picture
#   or my child’s picture to be taken and used to promote MLT gardens) If you do
#   not, please inform the photographer at the event that you
#   or your child does not wish to be photographed.
#
#
#   Joining
#
#   - I have read through this application and agree to support this garden as a
#   member or a volunteer (has to be agreed to)
# entrypoint: true
# custom:
#   kind: statement
#   topic: "membership"
#   terms:
#     - "address"
#     - "phone"
#     - "joining-as"
#     - "eighteen"
#     - "gardened-before"
#     - "past-experience"
#     - "hopes"
#     - "wants-a-bed"
#     - "grows"
#     - "grows-kinds"
#     - "neighborhood"
#     - "activities"
#     - "groups"
#     - "family"
#     - "childrens-programs"
#     - "workshops"
#     - "maintenance"
#     - "other-work"
#     - "would-represent"
#     - "keeps-the-rules"
#     - "photographs"
#     - "supports-the-garden"
#   standard: "membership.fairgarden.org/policies/application"
decision := {"statement": statement, "terms": terms, "form": form, "unanswered": unanswered}

# What it says, in words.
# METADATA
# description: >-
#   Please answer the Questions below. This application needs to be completed by
#   new members and volunteers, and will be kept by the garden group.
#
#
#   It will help the group to identify common goals
#   and populations to be served by this community garden.
#
#   - Address (can be left empty)
#
#   - Telephone (can be left empty)
#
#   - Do you want to be a garden member, or a volunteer?
#   (A garden member or A volunteer) Volunteers do not have to pay dues,
#   attend meetings or represent the garden, and cannot vote
#   or serve as a garden officer.
#
#   - Are you 18 or older? (yes or no; asked only after “A garden member” to “Do
#   you want to be a garden member, or a volunteer?”)
#   You must be 18 or older to be a voting member in the garden.
#
#
#   Gardening
#
#   - Do you have past gardening experience? (yes or no; can be left empty)
#
#   - What is your past garden experience? (can be left empty;
#   asked only after “yes” to “Do you have past gardening experience?”)
#
#   - What hopes and wishes do you have about the membership of the community
#   garden? (can be left empty)
#
#   - Would you be interested to have a garden bed?
#   (yes or no; can be left empty) Each garden member can occupy one.
#   New members wait on a list if there are no beds available,
#   and volunteers have less priority.
#
#   - Do you want to grow vegetables, fruits, flowers?
#   (any of Vegetables, Fruits, and Flowers; can be left empty)
#
#   - What kind are you interested to grow? (can be left empty)
#
#
#   The neighborhood and the garden
#
#   - What are positive and negative aspects of your neighborhood?
#   (can be left empty)
#
#   - What kind of activities are you most interested in seeing in the community
#   garden? (any of Community, social events; Educational programming for school
#   groups; Vegetable and fruit gardening; General garden caretaking / open
#   hours; can be left empty)
#
#   - Are there special groups or community programs
#   that you would like to see working in the community garden?
#   (can be left empty)
#
#   - If you are joining as a family and would like to involve your children
#   please put the names and ages of your family members below.
#   (can be left empty)
#
#
#   What you could help with
#
#   - Will you be able to help with children’s programs?
#   (yes or no; can be left empty)
#
#   - Will you be able to attend Green Thumb, Green Guerillas,
#   Health Department workshops? (yes or no; can be left empty) That qualifies
#   the garden to receive giveaways of lumber, soil, compost, tools,
#   horticulture support, information on how to handle rodent problems.
#
#   - Will you be physically able to help in the maintenance of the garden?
#   (yes or no; can be left empty) The garden group is responsible for keeping
#   the front of the garden free of litter, snow and ice.
#   Sometimes the gardeners will need to build or fix broken items in
#   the garden.
#
#   - Are you more interested in other needed work in the garden like phone
#   calls, keeping contact to The Manhattan Land Trust, Green Thumb,
#   Green Guerillas, or other outside groups? (yes or no; can be left empty)
#
#
#   The Manhattan Land Trust
#
#
#   This garden is one of fourteen gardens in the Manhattan Land Trust.
#   Every two years each garden has to sign a License Agreement,
#   pay membership fees to The Manhattan Land Trust of $100 per year,
#   License Agreement sign-up fee of $10, contribute to the Liability Insurance
#   Costs, sign a Fiscal Sponsorship Agreement with MLT
#   and participate in the Annual membership meetings.
#
#
#   Each garden group has to vote on one representative
#   and one alternate as the voting rep to send to the annual meeting.
#   They are the official garden representatives.
#
#   - Would you eventually be willing and able to serve in this position?
#   (yes or no; can be left empty; asked only after “A garden member” to “Do you
#   want to be a garden member, or a volunteer?”)
#
#
#   Garden rules
#
#
#   These are some of the Garden Rules. The rest are in the By-Laws,
#   which the Executive Committee goes over with you.
#
#   - No alcoholic beverages or illicit drugs are allowed in the garden
#
#   - No children are allowed in the garden without adult supervision
#
#   - Gardeners are respectful to each other and to guests of the garden,
#   and bring a problem to a garden meeting
#
#   - The official closing hour for the garden is 9:00 pm,
#   except for garden members
#
#   - Everyone keeps their bed space and the garden clean of trash and debris,
#   and helps clean up at the end of an event
#
#   - Events and parties must be agreed upon by a majority vote of
#   the membership
#
#
#   Will you be able to abide by them?
#
#   - I will abide by the Garden Rules, the By-Laws
#   and the garden’s License Agreement (has to be agreed to)
#
#
#   Photographs
#
#
#   We will be photographing events and workshops at all MLT gardens.
#   We use these pictures to promote The Manhattan Land Trust
#   and get funding to support our garden mission.
#
#   - Do you consent to have your or your child’s picture taken?
#   (I do not mind if my picture or my child’s picture is taken
#   and used to promote MLT gardens or I do not wish my picture
#   or my child’s picture to be taken and used to promote MLT gardens) If you do
#   not, please inform the photographer at the event that you
#   or your child does not wish to be photographed.
#
#
#   Joining
#
#   - I have read through this application and agree to support this garden as a
#   member or a volunteer (has to be agreed to)
statement := said.description if said := rego.metadata.rule()

# What it settles.
# METADATA
# custom:
#   terms:
#     address: {asks: "Address", answer: "address", required: false}
#     phone: {asks: "Telephone", answer: "phone", required: false}
#     "joining-as":
#       asks: "Do you want to be a garden member, or a volunteer?"
#       answer: "one"
#       required: true
#       help: "Volunteers do not have to pay dues,
#         attend meetings or represent the garden,
#         and cannot vote or serve as a garden officer."
#       options:
#         - {id: "a-member", label: "A garden member"}
#         - {id: "a-volunteer", label: "A volunteer"}
#     eighteen:
#       asks: "Are you 18 or older?"
#       answer: "yes-no"
#       required: true
#       help: "You must be 18 or older to be a voting member in the garden."
#       when: {question: "joining-as", is: ["a-member"]}
#     "gardened-before":
#       asks: "Do you have past gardening experience?"
#       answer: "yes-no"
#       required: false
#     "past-experience":
#       asks: "What is your past garden experience?"
#       answer: "paragraph"
#       required: false
#       when: {question: "gardened-before", is: ["yes"]}
#     hopes:
#       asks: "What hopes and wishes do you have about the membership of the
#         community garden?"
#       answer: "paragraph"
#       required: false
#     "wants-a-bed":
#       asks: "Would you be interested to have a garden bed?"
#       answer: "yes-no"
#       required: false
#       help: "Each garden member can occupy one.
#         New members wait on a list if there are no beds available,
#         and volunteers have less priority."
#     grows:
#       asks: "Do you want to grow vegetables, fruits, flowers?"
#       answer: "several"
#       required: false
#       options:
#         - {id: "vegetables", label: "Vegetables"}
#         - {id: "fruits", label: "Fruits"}
#         - {id: "flowers", label: "Flowers"}
#     "grows-kinds":
#       asks: "What kind are you interested to grow?"
#       answer: "paragraph"
#       required: false
#     neighborhood:
#       asks: "What are positive and negative aspects of your neighborhood?"
#       answer: "paragraph"
#       required: false
#     activities:
#       asks: "What kind of activities are you most interested in seeing in the
#         community garden?"
#       answer: "several"
#       required: false
#       options:
#         - id: "community-social-events"
#           label: "Community, social events"
#         - id: "educational-programming-for-school-groups"
#           label: "Educational programming for school groups"
#         - id: "vegetable-and-fruit-gardening"
#           label: "Vegetable and fruit gardening"
#         - id: "general-garden-caretaking-open-hours"
#           label: "General garden caretaking / open hours"
#     groups:
#       asks: "Are there special groups or community programs
#         that you would like to see working in the community garden?"
#       answer: "paragraph"
#       required: false
#     family:
#       asks: "If you are joining as a family and would like to involve your
#         children please put the names and ages of your family members below."
#       answer: "paragraph"
#       required: false
#     "childrens-programs":
#       asks: "Will you be able to help with children’s programs?"
#       answer: "yes-no"
#       required: false
#     workshops:
#       asks: "Will you be able to attend Green Thumb, Green Guerillas,
#         Health Department workshops?"
#       answer: "yes-no"
#       required: false
#       help: "That qualifies the garden to receive giveaways of lumber, soil,
#         compost, tools, horticulture support, information on how to handle
#         rodent problems."
#     maintenance:
#       asks: "Will you be physically able to help in the maintenance of
#         the garden?"
#       answer: "yes-no"
#       required: false
#       help: "The garden group is responsible for keeping the front of the
#         garden free of litter, snow and ice. Sometimes the gardeners will need
#         to build or fix broken items in the garden."
#     "other-work":
#       asks: "Are you more interested in other needed work in the garden like
#         phone calls, keeping contact to The Manhattan Land Trust, Green Thumb,
#         Green Guerillas, or other outside groups?"
#       answer: "yes-no"
#       required: false
#     "would-represent":
#       asks: "Would you eventually be willing and able to serve in
#         this position?"
#       answer: "yes-no"
#       required: false
#       when: {question: "joining-as", is: ["a-member"]}
#     "keeps-the-rules":
#       asks: "I will abide by the Garden Rules,
#         the By-Laws and the garden’s License Agreement"
#       answer: "agree"
#       required: true
#     photographs:
#       asks: "Do you consent to have your or your child’s picture taken?"
#       answer: "one"
#       required: true
#       help: "If you do not, please inform the photographer at the event
#         that you or your child does not wish to be photographed."
#       options:
#         - id: "yes"
#           label: "I do not mind if my picture or my child’s picture is taken
#             and used to promote MLT gardens"
#         - id: "no"
#           label: "I do not wish my picture or my child’s picture to be taken
#             and used to promote MLT gardens"
#     "supports-the-garden":
#       asks: "I have read through this application
#         and agree to support this garden as a member or a volunteer"
#       answer: "agree"
#       required: true
terms := said.custom.terms if said := rego.metadata.rule()

# The form, from the top of the page to its foot.
# METADATA
# custom:
#   form:
#     - words: "Please answer the Questions below.
#         This application needs to be completed by new members and volunteers,
#         and will be kept by the garden group."
#     - words: "It will help the group to identify common goals
#         and populations to be served by this community garden."
#     - question: "address"
#     - question: "phone"
#     - question: "joining-as"
#     - question: "eighteen"
#     - heading: "Gardening"
#     - question: "gardened-before"
#     - question: "past-experience"
#     - question: "hopes"
#     - question: "wants-a-bed"
#     - question: "grows"
#     - question: "grows-kinds"
#     - heading: "The neighborhood and the garden"
#     - question: "neighborhood"
#     - question: "activities"
#     - question: "groups"
#     - question: "family"
#     - heading: "What you could help with"
#     - question: "childrens-programs"
#     - question: "workshops"
#     - question: "maintenance"
#     - question: "other-work"
#     - heading: "The Manhattan Land Trust"
#     - words: "This garden is one of fourteen gardens in the Manhattan Land
#         Trust. Every two years each garden has to sign a License Agreement,
#         pay membership fees to The Manhattan Land Trust of $100 per year,
#         License Agreement sign-up fee of $10, contribute to the Liability
#         Insurance Costs, sign a Fiscal Sponsorship Agreement with MLT
#         and participate in the Annual membership meetings."
#     - words: "Each garden group has to vote on one representative
#         and one alternate as the voting rep to send to the annual meeting.
#         They are the official garden representatives."
#     - question: "would-represent"
#     - heading: "Garden rules"
#     - words: "These are some of the Garden Rules.
#         The rest are in the By-Laws, which the Executive Committee goes over
#         with you.\n- No alcoholic beverages or illicit drugs are allowed in
#         the garden\n- No children are allowed in the garden without adult
#         supervision\n- Gardeners are respectful to each other
#         and to guests of the garden, and bring a problem to a garden
#         meeting\n- The official closing hour for the garden is 9:00 pm,
#         except for garden members\n- Everyone keeps their bed space
#         and the garden clean of trash and debris,
#         and helps clean up at the end of an event\n- Events
#         and parties must be agreed upon by a majority vote of the membership"
#     - words: "Will you be able to abide by them?"
#     - question: "keeps-the-rules"
#     - heading: "Photographs"
#     - words: "We will be photographing events and workshops at all MLT
#         gardens. We use these pictures to promote The Manhattan Land Trust
#         and get funding to support our garden mission."
#     - question: "photographs"
#     - heading: "Joining"
#     - question: "supports-the-garden"
form := said.custom.form if said := rego.metadata.rule()

# The questions that need an answer and have none, of those that are asked.
unanswered contains id if {
	some id, question in terms
	question.required
	is_asked(question)
	not id in answered
}

is_asked(question) if not question.when

is_asked(question) if input.facts[question.when.question] in question.when.is

# The questions that have one, each as it is answered.
answered contains id if {
	some id, question in terms
	is_answer(question, input.facts[id])
}

is_answer(question, said) if {
	question.answer in {"line", "paragraph", "phone", "address"}
	is_string(said)
	said != ""
}

is_answer(question, said) if {
	question.answer == "yes-no"
	said in {"yes", "no"}
}

is_answer(question, "yes") if question.answer == "agree"

is_answer(question, said) if {
	question.answer == "one"
	some option in question.options
	option.id == said
}

is_answer(question, said) if {
	question.answer == "several"
	some option in question.options
	option.id in said
}
