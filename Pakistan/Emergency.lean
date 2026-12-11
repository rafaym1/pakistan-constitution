import Pakistan.Basic
/-!
# Part X: Emergency provisions (Arts. 232–236)
Durations here are in months.
-/
namespace Pakistan

/-- Grounds in Art. 232(1). -/
inductive Ground | war | externalAggression | internalDisturbance
  deriving DecidableEq

/-- First proviso to Art. 232(1): only internal disturbance needs the Assembly's resolution. -/
def MayProclaim (g : Ground) (assemblyResolution : Prop) : Prop :=
  g = .internalDisturbance → assemblyResolution

/-- A Proclamation under Art. 232, the National Assembly not being dissolved. -/
structure Emergency where
  /-- Approved by joint sitting within two months, Art. 232(7)(a). -/
  approved : Prop
  /-- Month in which it was disapproved or revoked, if ever; Arts. 232(7)(b), 236(1). -/
  ended : Option Nat

def Emergency.inForce (e : Emergency) (month : Nat) : Prop :=
  (month < 2 ∨ e.approved) ∧ ∀ m, e.ended = some m → month < m

/-- Unapproved, it lapses after two months. -/
theorem emergency_lapses (e : Emergency) (h : ¬ e.approved) (m : Nat) (hm : 2 ≤ m) :
    ¬ e.inForce m := by
  rintro ⟨h' | h', _⟩
  · omega
  · exact h h'

/-- **No sunset.** Once approved and never disapproved or revoked, an Art. 232 emergency is in
force for ever: there is no renewal requirement and no outer limit. -/
theorem emergency_has_no_sunset : ∃ e : Emergency, ∀ month, e.inForce month :=
  ⟨⟨True, none⟩, fun _ => ⟨Or.inr trivial, fun _ h => nomatch h⟩⟩

/-- A Proclamation under Art. 234 (failure of constitutional machinery in a Province). -/
structure GovernorsRule where
  months : Nat
  approved : Prop

/-- Art. 234(3): two months unless approved, and six at the very most. -/
def GovernorsRule.valid (g : GovernorsRule) : Prop :=
  (¬ g.approved → g.months ≤ 2) ∧ g.months ≤ 6

/-- By contrast, Governor's rule always ends within six months. -/
theorem governors_rule_bounded (g : GovernorsRule) (h : g.valid) : g.months ≤ 6 := h.2

/-- Art. 232(6): extending the National Assembly's term, in months: at most one year, and not
past six months after the emergency ends. -/
def ExtensionOK (extension remainingEmergency : Nat) : Prop :=
  extension ≤ 12 ∧ extension ≤ remainingEmergency + 6

/-- Provisos to Arts. 232(2)(c) and 234(1): powers of a Province's bodies that may be assumed. -/
inductive ProvincialBody | government | assembly | highCourt | other
  deriving DecidableEq

def assumable : ProvincialBody → Bool
  | .government | .other => true
  | .assembly | .highCourt => false

/-- The High Courts are out of reach in both kinds of emergency. -/
theorem high_courts_protected : assumable .highCourt = false := rfl

end Pakistan
