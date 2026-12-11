import Pakistan.Basic
/-!
# Part II, Chapter 1: Fundamental Rights (Arts. 8–28), and Art. 233

Phrases such as "reasonable restriction" are deliberately not given a meaning:
they appear as arbitrary propositions supplied by whoever applies the model.
-/
namespace Pakistan

/-- The Articles conferring Fundamental Rights. -/
inductive Right
  | a9 | a9A | a10 | a10A | a11 | a12 | a13 | a14 | a15 | a16 | a17 | a18 | a19 | a19A
  | a20 | a21 | a22 | a23 | a24 | a25 | a25A | a26 | a27 | a28
  deriving DecidableEq, Repr

/-- A law, described only by the facts Art. 8 asks about. -/
structure Law where
  /-- Open-textured: is the law inconsistent with this right, after any permitted restriction? -/
  inconsistent : Right → Prop
  /-- Art. 8(3)(a): members of the Armed Forces or police, for duty or discipline. -/
  forcesDiscipline : Prop
  /-- Art. 8(3)(b): protected by the First Schedule. -/
  firstSchedule : Prop

def Law.exempt (l : Law) : Prop := l.forcesDiscipline ∨ l.firstSchedule

/-- Art. 8(1)–(3): void on the ground of this right. -/
def Law.voidFor (l : Law) (r : Right) : Prop := l.inconsistent r ∧ ¬ l.exempt

/-- Art. 8(3): an exempt law is never void for inconsistency with any Fundamental Right. -/
theorem exempt_never_void (l : Law) (h : l.exempt) (r : Right) : ¬ l.voidFor r :=
  fun hv => hv.2 h

/-! ## Arrest and preventive detention, Art. 10 -/

structure Arrest where
  informedOfGrounds : Prop
  counselAllowed : Prop
  /-- Hours in custody, excluding the journey to the magistrate. -/
  hours : Nat
  magistrateAuthority : Prop
  preventive : Prop
  enemyAlien : Prop

/-- Art. 10(1), (2), (3), (9). -/
def Arrest.lawful (a : Arrest) : Prop :=
  a.preventive ∨ a.enemyAlien ∨
    (a.informedOfGrounds ∧ a.counselAllowed ∧ (24 < a.hours → a.magistrateAuthority))

structure PreventiveDetention where
  months : Nat
  /-- Number of completed three-month periods already approved by the Review Board. -/
  approvals : Nat
  publicOrder : Prop
  /-- Proviso to Art. 10(7): enemy agents, security of Pakistan, anti-national activity. -/
  securityCase : Prop

/-- Art. 10(4) and (7), for a detention inside one window of twenty-four months. -/
def PreventiveDetention.lawful (d : PreventiveDetention) : Prop :=
  d.months ≤ 3 * (d.approvals + 1) ∧
  (d.securityCase ∨ ((d.publicOrder → d.months ≤ 8) ∧ d.months ≤ 12))

/-- Without the Review Board nobody may be held preventively beyond three months,
even in a security case. -/
theorem no_board_three_months (d : PreventiveDetention) (h : d.lawful) (h0 : d.approvals = 0) :
    d.months ≤ 3 := by
  have := h.1; omega

/-- In a security case Art. 10(7) sets no ceiling: any length is lawful with enough approvals. -/
theorem security_detention_unbounded (n : Nat) :
    ∃ d : PreventiveDetention, d.lawful ∧ d.months = n :=
  ⟨⟨n, n, False, True⟩, ⟨by show n ≤ 3 * (n + 1); omega, Or.inl trivial⟩, rfl⟩

/-! ## Children, Arts. 11(3) and 25A -/

/-- Art. 25A: free and compulsory education from five to sixteen. -/
def EntitledToEducation (age : Nat) : Prop := 5 ≤ age ∧ age ≤ 16

/-- Art. 11(3): no child below fourteen in any factory, mine or other hazardous employment. -/
def ProtectedFromHazardousWork (age : Nat) : Prop := age < 14

/-- The ages that must be in school yet are outside the hazardous-work ban: 14 to 16. -/
theorem schooling_work_gap (age : Nat) :
    (EntitledToEducation age ∧ ¬ ProtectedFromHazardousWork age) ↔ 14 ≤ age ∧ age ≤ 16 := by
  unfold EntitledToEducation ProtectedFromHazardousWork; omega

/-! ## Rights during a Proclamation of Emergency, Art. 233(1) -/

/-- The rights that cease to limit the State automatically under Art. 233(1). -/
def liftedInEmergency : Right → Bool
  | .a15 | .a16 | .a17 | .a18 | .a19 | .a24 => true
  | _ => false

/-- Liberty, fair trial, dignity, religion and equality are not lifted by Art. 233(1). -/
theorem core_rights_survive :
    ∀ r ∈ [Right.a9, .a10, .a10A, .a11, .a12, .a13, .a14, .a20, .a25],
      liftedInEmergency r = false := by decide

/-- Free speech is lifted, yet the right to information (added in 2010) is not listed. -/
theorem information_outlasts_speech :
    liftedInEmergency .a19 = true ∧ liftedInEmergency .a19A = false := by decide

/-- Art. 233(2): court enforcement of any right may be suspended by Order if it is named there. -/
def Enforceable (order : List Right) (r : Right) : Prop := r ∉ order

/-- So survival under 233(1) does not guarantee a remedy: an Order can name any right at all. -/
theorem any_right_unenforceable (r : Right) : ∃ order, ¬ Enforceable order r :=
  ⟨[r], by simp [Enforceable]⟩

end Pakistan
