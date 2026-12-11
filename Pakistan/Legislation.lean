import Pakistan.Basic
/-!
# How a federal Bill becomes law; Ordinances
Arts. 70, 73, 75, 89, 128.

A Bill is a finite-state machine: `next` gives the stage after each event, and `none` means
the Constitution provides no such move.
-/
namespace Pakistan

inductive Stage
  | originHouse | otherHouse
  /-- Back in the originating House with amendments, Art. 70(2). -/
  | reconsider
  /-- Joint sitting after disagreement, Art. 70(3). -/
  | joint
  /-- First presentation to the President, Art. 75(1). -/
  | presented
  /-- Returned; before a joint sitting under Art. 75(2). -/
  | returned
  /-- Second presentation, Art. 75(2). -/
  | presentedAgain
  | law
  | dead
  deriving DecidableEq, Repr

inductive Event
  | pass | passAmended
  /-- Rejection, or ninety days without passing. -/
  | fail
  | assent
  /-- The President returns the Bill, Art. 75(1)(b). -/
  | sendBack
  /-- The ten days allowed to the President run out in silence. -/
  | silence
  deriving DecidableEq, Repr

/-- The only way forward at each stage. `money` marks a Money Bill (Art. 73). -/
def next (money : Bool) : Stage → Event → Option Stage
  | .originHouse, .pass => some (if money then .presented else .otherHouse)
  | .originHouse, .fail => some .dead
  | .otherHouse, .pass => some .presented
  | .otherHouse, .passAmended => some .reconsider
  | .otherHouse, .fail => some .joint
  | .reconsider, .pass => some .presented
  | .reconsider, .fail => some .joint
  | .joint, .pass => some .presented
  | .joint, .fail => some .dead
  | .presented, .assent => some .law
  | .presented, .sendBack => if money then none else some .returned
  | .presented, .silence => some .presented  -- no deemed assent at this stage
  | .returned, .pass => some .presentedAgain
  | .returned, .passAmended => some .presentedAgain
  | .returned, .fail => some .dead
  | .presentedAgain, .assent => some .law
  | .presentedAgain, .silence => some .law   -- Art. 75(2): deemed assent
  | _, _ => none

def run (money : Bool) (s : Stage) : List Event → Option Stage
  | [] => some s
  | e :: es => (next money s e).bind (run money · es)

/-- The Senate is never asked to pass a Money Bill (Art. 73(1A)). -/
theorem money_bill_skips_senate : run true .originHouse [.pass, .assent] = some .law := by decide

/-- A Bill the other House rejects can still become law through a joint sitting. -/
theorem other_house_has_no_veto :
    run false .originHouse [.pass, .fail, .pass, .assent] = some .law := by decide

/-- A Bill the President returns becomes law if Parliament passes it again and the President
then says nothing. -/
theorem president_cannot_block_repassed_bill :
    run false .presented [.sendBack, .pass, .silence] = some .law := by decide

/-- A Money Bill cannot be returned. -/
theorem money_bill_not_returnable : next true .presented .sendBack = none := by decide

/-- **The silence gap.** Art. 75(1) says the President *shall* act within ten days, but deems
assent only after a Bill has been returned and passed again (Art. 75(2)). On first presentation,
silence for any length of time never makes the Bill law. -/
theorem silence_on_first_presentation (money : Bool) (n : Nat) :
    run money .presented (List.replicate n .silence) = some .presented := by
  induction n with
  | zero => rfl
  | succ n ih => simpa [List.replicate_succ, run, next] using ih

/-- At a joint sitting the whole Senate can be outvoted by the National Assembly alone. -/
theorem na_outvotes_senate_jointly : MajorityVoting naSeats senateSeats := by
  unfold MajorityVoting naSeats senateSeats; omega

/-! ## Ordinances -/

/-- Art. 89(1): not while either House is in session. `satisfied` is the President's judgment
that immediate action is necessary. -/
def MayPromulgate (naInSession senateInSession satisfied : Prop) : Prop :=
  ¬ naInSession ∧ ¬ senateInSession ∧ satisfied

structure Ordinance where
  federal : Bool
  /-- Resolutions extending it. -/
  extensions : Nat

/-- One period: 120 days federally (Art. 89(2)), 90 provincially (Art. 128(2)). -/
def Ordinance.period (o : Ordinance) : Nat := if o.federal then 120 else 90

/-- "Extension for a further period may be made only once." -/
def Ordinance.valid (o : Ordinance) : Prop := o.extensions ≤ 1

/-- Days after promulgation when it stands repealed, if not disapproved or withdrawn sooner. -/
def Ordinance.expiry (o : Ordinance) : Nat := o.period * (1 + o.extensions)

/-- No Ordinance outlives 240 days (federal) or 180 days (provincial). The text does not say
whether a lapsed Ordinance may be promulgated afresh, and neither does this theorem. -/
theorem ordinance_max (o : Ordinance) (h : o.valid) :
    o.expiry ≤ if o.federal then 240 else 180 := by
  unfold Ordinance.valid at h
  unfold Ordinance.expiry Ordinance.period
  split <;> omega

end Pakistan
