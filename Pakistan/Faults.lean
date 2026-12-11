import Pakistan.Quotes
/-!
# Faults in the text

Candidates came from `tools/scan.py` and from reading; each was then checked against the text.
`cite` proves words are there; `absent` proves words are nowhere in the Article. Neither proves
that the difference is a mistake: some may be deliberate. `Findings.lean` says how sure we are.
-/
namespace Pakistan.Fault

/-! ## References that miss -/

/-- Water decisions are subject to "clause (5) of Article 154"… -/
cite water_points_at : art155 says "subject to the provisions of clause (5) of Article 154"
/-- …which is about rules of procedure… -/
cite what_is_there : art154 says "(5) Until Majlis-e-Shoora (Parliament) makes provision by law in this behalf, the Council may make its rules of procedure."
/-- …while the appeal to Parliament is clause (7). The Eighteenth Amendment renumbered both. -/
cite what_was_meant : art154 says "(7) If the Federal Government or a Provincial Government is dissatisfied with a decision of the Council"

/-- The Supreme Court's seat is "subject to clause (3)", but Article 183 has no clause (3). -/
cite seat_points_at : art183 says "shall, subject to clause (3), be at Islamabad"
absent seat_no_clause_3 : art183 lacks ". (3)"

/-- A transitional Article points at Article 51(2A), which no longer exists. -/
cite first_assembly_points_at : art271 says "clause (2A) of Article 51"
absent no_clause_2A : art51 lacks "(2A)"

/-- Acting Judges of the Federal Constitutional Court are appointed "in the manner provided in"
a clause that only establishes the Commission. The matching rule for the Supreme Court points at
the clause on appointment. -/
cite acting_judge_points_at : art175K says "in the manner provided in clause (1) of Article 175A"
cite acting_judge_mirror : art181 says "in the manner provided in clause (1) of Article 177"
cite what_175A_1_says : art175A says "(1) There shall be a Judicial Commission of Pakistan"

/-! ## Twin rules that differ -/

/-- Federal votes on account run for four months, provincial ones for three. -/
cite four_months : art85 says "not exceeding four months"
cite three_months : art125 says "not exceeding three months"
/-- Yet spending while an Assembly is dissolved is four months for both. -/
cite four_months_dissolved : art86 says "not exceeding four months"
cite four_months_dissolved_pa : art126 says "not exceeding four months"

/-- A Prime Minister is safe from no-confidence during the budget; a Chief Minister is not. -/
cite budget_shield : art95 says "while the National Assembly is considering demands for grants"
absent no_budget_shield : art136 lacks "demands for grants"

/-- A Prime Minister who has resigned cannot advise dissolution; for a Chief Minister the text
does not say. -/
cite pm_resigned : art58 says "continuing in office after his resignation"
absent cm_resigned : art112 lacks "resignation"

/-- Service as a High Court Judge may be added up for the Supreme Court, but the words that allow
it are missing for the Federal Constitutional Court. -/
cite sc_aggregate : art177 says "for a period of, or for periods aggregating, not less than five years"
cite fcc_period : art175C says "for a period of not less than five years, been a Judge of a High Court"
absent fcc_no_aggregate : art175C lacks "aggregating"

/-- Free speech is on the list of rights that yield to an Emergency; the right to information,
Article 19A, is not. -/
cite speech_listed : art233 says "15, 16, 17, 18, 19, and 24"
absent information_unlisted : art233 lacks "19A"

/-! ## One word, two meanings -/

/-- Twenty years' experience for the Election Commission, fifteen everywhere else. -/
cite technocrat_213 : art213 says "has at least twenty years of experience"
cite technocrat_260 : art260 says "sixteen years of education and fifteen years of experience"

/-- Article 62(1) lists qualifications; clause (2) calls two of them disqualifications. -/
cite qualifications : art62 says "shall not be qualified to be elected or chosen as a member"
cite called_disqualifications : art62 says "The disqualifications specified in paragraphs (d) and (e)"

/-- The court's name is wrong in the clause on removing Judges. -/
cite misnamed : art209 says "a Judge of the Federal Constitution Court"

end Pakistan.Fault
