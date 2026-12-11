import Pakistan.Basic
/-!
# Federation and Provinces
Arts. 141–144, 153, 154, 156, 232(2)(a), and the Federal Legislative List (Fourth Schedule).
-/
namespace Pakistan

/-- What a law is about, as far as Art. 142 cares. -/
inductive Subject
  /-- Entry `n` of Part I of the Federal Legislative List. -/
  | part1 (n : Nat)
  /-- Entry `n` of Part II of the Federal Legislative List. -/
  | part2 (n : Nat)
  /-- Criminal law, criminal procedure and evidence, Art. 142(b). -/
  | criminal
  /-- Anything else: the Provinces' residue, Art. 142(c). -/
  | residual
  deriving DecidableEq, Repr

/-- Entries of Part I still in force: 1–59 less those omitted by the Eighteenth Amendment. -/
def part1Entries : List Nat :=
  (List.range 60).filter fun n => 0 < n && !([21, 33, 38, 40, 45, 46].contains n)

def part2Entries : List Nat := (List.range 19).filter (0 < ·)

theorem list_sizes : part1Entries.length = 53 ∧ part2Entries.length = 18 := by decide

inductive Legislature | parliament | province
  deriving DecidableEq, Repr

/-- Circumstances that change who may legislate. -/
structure Context where
  /-- The area is in a Province (otherwise Art. 142(d) applies). -/
  inProvince : Bool := true
  /-- A Proclamation of Emergency is in force, Art. 232(2)(a). -/
  emergency : Bool := false
  /-- The Assembly has asked Parliament to legislate, Art. 144. -/
  requested : Bool := false

/-- Arts. 142, 144 and 232(2)(a). -/
def competent (c : Context) : Legislature → Subject → Bool
  | .parliament, .residual => !c.inProvince || c.emergency || c.requested
  | .parliament, _ => true
  | .province, .residual | .province, .criminal => c.inProvince
  | .province, _ => false

/-- There is no legislative vacuum: some legislature is always competent. -/
theorem no_vacuum (c : Context) (s : Subject) : ∃ l, competent c l s = true := by
  cases s with
  | residual =>
    cases h : c.inProvince
    · exact ⟨.parliament, by simp [competent, h]⟩
    · exact ⟨.province, by simp [competent, h]⟩
  | _ => exact ⟨.parliament, rfl⟩

/-- In ordinary times, criminal law is the *only* field both may legislate on. -/
theorem only_criminal_is_shared (s : Subject) :
    (competent {} .parliament s = true ∧ competent {} .province s = true) ↔ s = .criminal := by
  cases s <;> simp [competent]

/-- Parliament cannot ordinarily legislate on a residual subject within a Province… -/
theorem residue_is_provincial : competent {} .parliament .residual = false := by decide

/-- …but any Proclamation of Emergency opens the whole field to it. -/
theorem emergency_opens_everything (c : Context) (h : c.emergency = true) (s : Subject) :
    competent c .parliament s = true := by
  cases s <;> simp [competent, h]

/-- Arts. 143 and 232(4): whose Act prevails when both are competent and they conflict. -/
def prevails (c : Context) (s : Subject) : Option Legislature :=
  if competent c .parliament s then some .parliament
  else if competent c .province s then some .province
  else none

/-- A provincial Act never prevails over a competent federal one. -/
theorem federal_supremacy (c : Context) (s : Subject) (h : competent c .parliament s = true) :
    prevails c s = some .parliament := by simp [prevails, h]

/-! ## Council of Common Interests, Arts. 153–154 -/

/-- The Prime Minister and three federal nominees. -/
def cciFederal : Nat := 1 + 3
/-- The four Chief Ministers. -/
def cciProvincial : Nat := 4

/-- **The Council can deadlock.** Neither side alone is a majority of the eight members, and
Art. 154(4) provides no casting vote. (Art. 154(7) lets a dissatisfied government go to a joint
sitting, but only about "a decision of the Council".) -/
theorem cci_deadlock :
    ¬ MajorityOfTotal cciFederal (cciFederal + cciProvincial) ∧
    ¬ MajorityOfTotal cciProvincial (cciFederal + cciProvincial) := by
  unfold MajorityOfTotal cciFederal cciProvincial; omega

/-- In the National Economic Council (Art. 156) the Provinces' eight members are a majority
of the thirteen. -/
theorem nec_provincial_majority : MajorityOfTotal (4 + 4) (1 + (4 + 4) + 4) := by
  unfold MajorityOfTotal; omega

/-! ## National Finance Commission, Art. 160(3A) -/

/-- The Provinces' share never falls from one Award to the next. -/
def AwardsOK (share : Nat → Nat) : Prop := ∀ n, share n ≤ share (n + 1)

/-- The provincial share is a ratchet: no later Award may go below any earlier one. -/
theorem nfc_ratchet (share : Nat → Nat) (h : AwardsOK share) {m n : Nat} (hmn : m ≤ n) :
    share m ≤ share n := by
  induction hmn with
  | refl => exact Nat.le_refl _
  | step _ ih => exact Nat.le_trans ih (h _)

end Pakistan
