import Pakistan.Basic
/-!
# Elections
Arts. 41, 51(2), 213, 215, 224, 224A, 226, and the Second Schedule.
-/
namespace Pakistan

/-- Arts. 51(2) and 106(2). -/
def MayVote (age : Nat) (citizen onRoll soundMind : Prop) : Prop :=
  citizen ∧ 18 ≤ age ∧ onRoll ∧ soundMind

/-- A person old enough to vote may still be too young to stand (Art. 62(1)(b)). -/
theorem voters_too_young_to_stand (age : Nat) :
    (18 ≤ age ∧ ¬ 25 ≤ age) ↔ 18 ≤ age ∧ age ≤ 24 := by omega

/-! ## Timing, Art. 224

Days are counted on a line; `expiry` is the day the Assembly's term is due to expire. -/

structure Poll where
  day : Nat
  resultDay : Nat
  /-- Results cannot precede the poll. -/
  causal : day ≤ resultDay

/-- Art. 224(1), word for word: the poll is "within a period of sixty days immediately
*following* the day on which the term … is due to expire", and the results are declared
"not later than fourteen days *before* that day". -/
def Art224_1 (expiry : Nat) (p : Poll) : Prop :=
  expiry < p.day ∧ p.day ≤ expiry + 60 ∧ p.resultDay + 14 ≤ expiry

/-- **Art. 224(1) read literally cannot be obeyed.** The results would be due before the poll.
("Preceding" would make it satisfiable, as `art224_1_if_preceding` shows. Art. 254 saves acts
done out of time, so elections are not thereby invalid.) -/
theorem art224_1_unsatisfiable (expiry : Nat) : ¬ ∃ p, Art224_1 expiry p := by
  rintro ⟨p, h1, _, h3⟩
  have := p.causal
  omega

/-- The same clause with "preceding" in place of "following". -/
theorem art224_1_if_preceding (expiry : Nat) (h : 60 ≤ expiry) :
    ∃ p : Poll, expiry - 60 ≤ p.day ∧ p.day < expiry ∧ p.resultDay + 14 ≤ expiry :=
  ⟨⟨expiry - 30, expiry - 20, by omega⟩, by dsimp only; omega⟩

/-- Art. 224(2), after an early dissolution: ninety days, results within fourteen of the poll. -/
def Art224_2 (dissolution : Nat) (p : Poll) : Prop :=
  dissolution ≤ p.day ∧ p.day ≤ dissolution + 90 ∧ p.resultDay ≤ p.day + 14

theorem art224_2_satisfiable (d : Nat) : ∃ p, Art224_2 d p :=
  ⟨⟨d + 90, d + 104, by omega⟩, by unfold Art224_2; dsimp only; omega⟩

/-! ## Electing the President, Second Schedule, paragraph 18 -/

/-- The smallest Provincial Assembly. -/
def smallestPA : Nat := paSeats .balochistan

theorem smallest_is_balochistan (p : Province) : smallestPA ≤ paSeats p := by
  cases p <;> decide

/-- Paragraph 18(1)(b) and (2): votes × smallest Assembly ÷ own Assembly, to the nearest whole.
The text does not say what to do with an exact half; this rounds it up. -/
def weighted (p : Province) (votes : Nat) : Nat :=
  (2 * votes * smallestPA + paSeats p) / (2 * paSeats p)

/-- Voting as one, every Province counts equally: sixty-five. -/
theorem provinces_equal (p : Province) : weighted p (paSeats p) = 65 := by
  cases p <;> decide

/-- The full strength of the electoral college. -/
theorem electoral_college : jointSeats + 4 * smallestPA = 692 := by decide

/-- **Rounding can erase votes:** two votes in the Punjab Assembly count for nothing. -/
theorem two_punjab_votes_count_zero : weighted .punjab 2 = 0 := by decide

/-- **Rounding can create votes:** the Punjab's 371 members split 3–3–365 count for more than
the sixty-five they are worth together. -/
theorem split_can_exceed_whole :
    3 + 3 + 365 = paSeats .punjab ∧
    65 < weighted .punjab 3 + weighted .punjab 3 + weighted .punjab 365 := by decide

/-- The unspecified case is real: eighty-four votes in Sindh are worth exactly 32½. -/
theorem sindh_exact_half : 2 * (84 * smallestPA) = 65 * paSeats .sindh := by decide

/-! ## Committees split evenly between Government and Opposition -/

/-- Arts. 213(2B) and 224A(1): half from each side. -/
theorem even_committee_deadlocks (n : Nat) : ¬ MajorityOfTotal n (2 * n) := by
  unfold MajorityOfTotal; omega

/-- What happens when the committee cannot decide. -/
inductive Fallback
  | electionCommissionDecides  -- Art. 224A(3), caretaker Prime Minister
  | incumbentContinues         -- Art. 215(1), second proviso, Election Commission itself

def deadlockFallback (caretaker : Bool) : Fallback :=
  if caretaker then .electionCommissionDecides else .incumbentContinues

end Pakistan
