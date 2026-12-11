import Pakistan.Basic
/-!
# Part XI: Amending the Constitution (Arts. 238–239)

The Constitution is modelled as a state that amendments change. Only two features are tracked:
the limits of each Province, and whether the safeguard in Art. 239(4) is still in the text.
That is enough to ask what the safeguard is worth.
-/
namespace Pakistan

structure Votes where
  na : Nat
  senate : Nat
  pa : Province → Nat
  assented : Prop

structure ConstitutionState (Territory : Type) where
  limits : Province → Territory
  /-- Art. 239(4) is part of the Constitution. -/
  provincialVeto : Bool

variable {Territory : Type}

/-- Art. 239(1)–(4): `s` may lawfully be amended into `t` by these votes. -/
def Amends (s : ConstitutionState Territory) (v : Votes) (t : ConstitutionState Territory) : Prop :=
  TwoThirds v.na naSeats ∧ TwoThirds v.senate senateSeats ∧ v.assented ∧
  (s.provincialVeto = true →
    ∀ p, t.limits p ≠ s.limits p → TwoThirds (v.pa p) (paSeats p))

/-- Reachable by a sequence of lawful amendments in which no Provincial Assembly casts a vote. -/
inductive ReachableWithoutProvinces :
    ConstitutionState Territory → ConstitutionState Territory → Prop
  | refl (s) : ReachableWithoutProvinces s s
  | step {s t u} (v : Votes) (hv : ∀ p, v.pa p = 0) (h : Amends s v t)
      (rest : ReachableWithoutProvinces t u) : ReachableWithoutProvinces s u

/-- No amendment passes without 224 members of the Assembly and 64 senators. -/
theorem amendment_votes (s t : ConstitutionState Territory) (v : Votes) (h : Amends s v t) :
    224 ≤ v.na ∧ 64 ≤ v.senate :=
  ⟨(twoThirds_na _).1 h.1, (twoThirds_senate _).1 h.2.1⟩

/-- Unlike an ordinary Bill, the Senate has a veto: 33 senators can block any amendment. -/
theorem thirty_three_senators_block (s t : ConstitutionState Territory) (v : Votes)
    (hmax : v.senate + 33 ≤ senateSeats) : ¬ Amends s v t := by
  intro h
  have := (amendment_votes s t v h).2
  unfold senateSeats at hmax
  omega

/-- **One step: the safeguard works.** While Art. 239(4) stands, no single amendment can change
a Province's limits without two-thirds of that Province's own Assembly. -/
theorem boundaries_protected (s t : ConstitutionState Territory) (v : Votes)
    (hs : s.provincialVeto = true) (h : Amends s v t) (p : Province)
    (hp : ¬ TwoThirds (v.pa p) (paSeats p)) : t.limits p = s.limits p :=
  Classical.byContradiction fun hne => hp (h.2.2.2 hs p hne)

def federalOnly : Votes := ⟨224, 64, fun _ => 0, True⟩

theorem federalOnly_passes : TwoThirds federalOnly.na naSeats ∧
    TwoThirds federalOnly.senate senateSeats :=
  ⟨(twoThirds_na _).2 (Nat.le_refl _), (twoThirds_senate _).2 (Nat.le_refl _)⟩

/-- **Two steps: it does not.** Art. 239(4) does not protect itself. Parliament may first repeal
it (which alters no Province's limits, so needs no Assembly's consent), then redraw any
boundary. So from the present text *every* arrangement of Provinces is reachable without one
vote in any Provincial Assembly.

This is a theorem about the text. Against it one may argue that the repealing Bill itself "has
the effect" of altering limits, or that some features are unamendable; but Art. 239(5)–(6) deny
courts jurisdiction over amendments and deny any limit on the amending power. -/
theorem safeguard_is_self_removable (s : ConstitutionState Territory)
    (target : Province → Territory) :
    ReachableWithoutProvinces s ⟨target, false⟩ := by
  refine .step federalOnly (fun _ => rfl) (t := ⟨s.limits, false⟩) ?_
    (.step federalOnly (fun _ => rfl) (t := ⟨target, false⟩) ?_ (.refl _))
  · exact ⟨federalOnly_passes.1, federalOnly_passes.2, trivial, fun _ _ hne => absurd rfl hne⟩
  · exact ⟨federalOnly_passes.1, federalOnly_passes.2, trivial,
      fun hveto => Bool.noConfusion hveto⟩

/-- Art. 239(5): courts' jurisdiction to question an amendment, on any ground. -/
def CourtMayReviewAmendment (_ground : String) : Prop := False

theorem amendments_unreviewable (g : String) : ¬ CourtMayReviewAmendment g := id

end Pakistan
