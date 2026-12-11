import Pakistan.Basic
/-!
# The Judicature after the Twenty-seventh Amendment
Arts. 175–212, especially 175A, 175B, 175E, 175F, 185, 189, 199, 201, 203GG, 209.
-/
namespace Pakistan

/-- A High Court's territory: a Province, or Islamabad. -/
inductive Circuit | province (p : Province) | islamabad
  deriving DecidableEq, Repr

inductive Court
  | fcc | sc | fsc
  | hc (c : Circuit)
  | subordinate (c : Circuit)
  deriving DecidableEq, Repr

/-- Whose decisions on law bind whom: Arts. 189, 201, 203GG. -/
def Binds : Court → Court → Prop
  | .fcc, d => d ≠ .fcc
  | .sc, d => d ≠ .sc ∧ d ≠ .fcc
  | .fsc, .hc _ | .fsc, .subordinate _ => True
  | .hc a, .subordinate b => a = b
  | _, _ => False

/-- Precedent has no cycles of length two: no two courts bind each other. -/
theorem binds_asymm (a b : Court) (h : Binds a b) : ¬ Binds b a := by
  cases a <;> cases b <;> simp_all [Binds]

theorem binds_trans (a b c : Court) (h₁ : Binds a b) (h₂ : Binds b c) : Binds a c := by
  cases a <;> cases b <;> cases c <;> simp_all [Binds]

/-- The Federal Constitutional Court is the unique apex: it binds every other court,
the Supreme Court included, and nothing binds it. -/
theorem fcc_is_apex (c : Court) : (c ≠ .fcc → Binds .fcc c) ∧ ¬ Binds c .fcc := by
  cases c <;> simp [Binds]

/-! ## Jurisdiction -/

inductive Matter
  | intergovernmental        -- Art. 175E(1)
  | fundamentalRightsOriginal -- Art. 175E(3)
  | presidentialReference    -- Art. 175H
  | writAppeal               -- Art. 175F(1)(c)
  | constitutionalAppeal     -- Art. 175F(1)(b)
  | ordinaryCriminalAppeal   -- Art. 185(2)(a)–(b)
  | ordinaryCivilAppeal      -- Art. 185(2)(d)–(e)
  | writPetition             -- Art. 199
  deriving DecidableEq, Repr

def forum : Matter → Court → Bool
  | .intergovernmental, .fcc | .fundamentalRightsOriginal, .fcc
  | .presidentialReference, .fcc | .writAppeal, .fcc | .constitutionalAppeal, .fcc => true
  | .ordinaryCriminalAppeal, .sc | .ordinaryCivilAppeal, .sc => true
  | .writPetition, .hc _ => true
  | _, _ => false

/-- The proviso to Art. 185(3): the two apex courts' dockets never overlap. -/
theorem apex_dockets_disjoint (m : Matter) : ¬ (forum m .fcc = true ∧ forum m .sc = true) := by
  cases m <;> decide

/-- Arts. 175E(3), proviso, and 199(1A): no suo motu rights jurisdiction in either court.
(Art. 175E(5) still lets the Federal Constitutional Court call up a *pending* case unasked.) -/
def RightsJurisdiction (applicationFiled : Prop) : Prop := applicationFiled

theorem no_suo_motu : ¬ RightsJurisdiction False := id

/-- Art. 245(3): no writ jurisdiction where the Armed Forces act in aid of civil power. -/
def WritAvailable (forcesInAid pendingBefore : Prop) : Prop := ¬ forcesInAid ∨ pendingBefore

/-! ## Judicial Commission, Art. 175A -/

structure Panel where
  judges : Nat
  others : Nat

def Panel.size (p : Panel) : Nat := p.judges + p.others

/-- Art. 175A(2). Judges: both Chief Justices, the next most senior Judge of each court, and
one jointly nominated. Others: Law Minister, Attorney-General, one advocate, four members of
Parliament, and one woman, non-Muslim or technocrat. -/
def jcApex : Panel := ⟨2 + 2 + 1, 1 + 1 + 1 + 4 + 1⟩
/-- Art. 175A(5): adds two judges, the Provincial Law Minister and an advocate. -/
def jcHighCourt : Panel := ⟨jcApex.judges + 2, jcApex.others + 2⟩
/-- Art. 175A(6): adds two judges, an advocate and a Federal Minister. -/
def jcIslamabad : Panel := ⟨jcApex.judges + 2, jcApex.others + 2⟩
/-- Art. 175A(7): adds two judges. -/
def jcShariat : Panel := ⟨jcApex.judges + 2, jcApex.others⟩

theorem jc_sizes : jcApex.size = 13 ∧ jcHighCourt.size = 17 ∧
    jcIslamabad.size = 17 ∧ jcShariat.size = 15 := by decide

/-- **Judges are a minority of every appointing body, and can be bypassed.** In each
configuration the non-judicial members alone are a majority of the total membership, which is
all Art. 175A(8) requires, while the judges alone never are. -/
theorem judges_not_needed_for_appointment :
    ∀ p ∈ [jcApex, jcHighCourt, jcIslamabad, jcShariat],
      MajorityOfTotal p.others p.size ∧ ¬ MajorityOfTotal p.judges p.size := by
  simp [MajorityOfTotal, Panel.size, jcApex, jcHighCourt, jcIslamabad, jcShariat]

/-- Art. 175A(3A), (3C): twelve parliamentarians choose each Chief Justice by two-thirds. -/
theorem chief_justice_votes (v : Nat) :
    (TwoThirds v 12 ↔ 8 ≤ v) ∧ (TwoThirds v 4 ↔ 3 ≤ v) := by
  unfold TwoThirds; omega

/-- The Committee's eight members from the National Assembly suffice with no senator. -/
theorem na_members_can_choose_chief_justice : TwoThirds 8 (8 + 4) := by
  unfold TwoThirds; omega

/-! ## Composition of the Federal Constitutional Court, Art. 175B(1) -/

/-- The first proviso and its Explanation: `k` Judges from each Province, and between one and
`k` from Islamabad. (Art. 260: "Judge" includes the Chief Justice.) -/
def FCCBalanced (n : Nat) : Prop := ∃ k i, 1 ≤ i ∧ i ≤ k ∧ n = 4 * k + i

/-- **Most small sizes are impossible.** A balanced court cannot have 1–4, 6–8, 11 or 12 Judges.
(The second proviso says an unbalanced court may still function.) -/
theorem fcc_impossible_sizes :
    ∀ n ∈ [1, 2, 3, 4, 6, 7, 8, 11, 12], ¬ FCCBalanced n := by
  intro n hn ⟨k, i, h1, h2, h3⟩
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hn
  omega

/-- Five is the smallest balanced court, and every size from thirteen to fifteen works. -/
theorem fcc_possible_sizes : ∀ n ∈ [5, 9, 10, 13, 14, 15], FCCBalanced n := by
  intro n hn
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hn
  rcases hn with rfl | rfl | rfl | rfl | rfl | rfl
  · exact ⟨1, 1, by omega⟩
  · exact ⟨2, 1, by omega⟩
  · exact ⟨2, 2, by omega⟩
  · exact ⟨3, 1, by omega⟩
  · exact ⟨3, 2, by omega⟩
  · exact ⟨3, 3, by omega⟩

/-! ## Tenure and removal -/

/-- Arts. 175I, 179, 195. -/
def retirementAge : Court → Option Nat
  | .fcc => some 68 | .sc => some 65 | .hc _ => some 62 | _ => none

/-- Arts. 175I and 179, for a Chief Justice appointed at age `age`: years until retirement. -/
def chiefJusticeYears (court : Court) (age : Nat) : Option Nat :=
  (retirementAge court).map fun r => min 3 (r - age)

/-- Art. 209(2): seven judges; a majority of four can report that a Judge be removed, and
Art. 209(7) allows no other way. -/
def sjcSize : Nat := 1 + 1 + 2 + 1 + 2

theorem sjc_majority (v : Nat) : MajorityOfTotal v sjcSize ↔ 4 ≤ v := by
  unfold MajorityOfTotal sjcSize; omega

/-- Art. 209(5)(d), 200(4): refusing a transfer is itself a ground of removal. -/
inductive RemovalGround | incapacity | inefficiency | misconduct | refusedTransfer

end Pakistan
