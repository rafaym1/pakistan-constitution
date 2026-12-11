import Pakistan.Basic
/-!
# Part IX and Chapter 3A of Part VII: Islamic provisions (Arts. 203C–203D, 227–230)

"Injunctions of Islam" is taken as an arbitrary predicate on laws. Nothing below depends on
what it says.
-/
namespace Pakistan

/-- Art. 228(2)–(3). -/
structure IslamicCouncil where
  members : Nat
  judges : Nat
  scholars : Nat
  women : Nat

def IslamicCouncil.valid (c : IslamicCouncil) : Prop :=
  8 ≤ c.members ∧ c.members ≤ 20 ∧ 2 ≤ c.judges ∧ c.members ≤ 3 * c.scholars ∧ 1 ≤ c.women ∧
  c.judges ≤ c.members ∧ c.scholars ≤ c.members ∧ c.women ≤ c.members

/-- The smallest lawful Council needs at least three scholars. -/
theorem council_min_scholars (c : IslamicCouncil) (h : c.valid) : 3 ≤ c.scholars := by
  unfold IslamicCouncil.valid at h; omega

section
variable {L : Type} (repugnant : L → Prop)

/-- Art. 227(1), as an obligation on legislatures: enact nothing repugnant. -/
def Art227 (enacted : L → Prop) : Prop := ∀ l, enacted l → ¬ repugnant l

/-- The kinds of law the Federal Shariat Court may not examine, Art. 203B(c). -/
structure ShariatExempt (L : Type) where
  constitution : L → Prop
  muslimPersonalLaw : L → Prop
  procedure : L → Prop

def Examinable (x : ShariatExempt L) (l : L) : Prop :=
  ¬ x.constitution l ∧ ¬ x.muslimPersonalLaw l ∧ ¬ x.procedure l

/-- Art. 203D(3)(b): a law ceases to have effect when the Court so holds and it is examinable.
Art. 227(2) says clause (1) has effect only in the manner the Part provides. -/
def CeasesForRepugnancy (x : ShariatExempt L) (held : L → Prop) (l : L) : Prop :=
  held l ∧ Examinable x l

/-- **Obligation and remedy come apart.** However repugnancy is understood, the Court cannot
strike down the Constitution, Muslim personal law, or procedural law. -/
theorem shariat_exempt_survives (x : ShariatExempt L) (held : L → Prop) (l : L)
    (h : x.constitution l ∨ x.muslimPersonalLaw l ∨ x.procedure l) :
    ¬ CeasesForRepugnancy x held l := by
  rintro ⟨_, h1, h2, h3⟩
  rcases h with h | h | h
  · exact h1 h
  · exact h2 h
  · exact h3 h

end

/-- Art. 230(3): the Council advises; a law may be made first, and adverse advice requires
only reconsideration. -/
inductive CouncilEffect | reconsideration | invalidity

def adverseAdvice : CouncilEffect := .reconsideration

end Pakistan
