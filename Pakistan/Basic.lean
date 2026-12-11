/-!
# Foundations: provinces, houses, seats, voting thresholds
Arts. 1, 50, 51, 55, 59, 72, 106.

Source: official Fourteenth Edition (Ministry of Law and Justice, November 2025),
which incorporates the Twenty-seventh Amendment.

Convention: statutory periods are natural numbers of days unless stated otherwise.
-/
namespace Pakistan

/-- Art. 1(2)(a). -/
inductive Province | balochistan | kp | punjab | sindh
  deriving DecidableEq, Repr

/-- Art. 260: "House" means the Senate or the National Assembly. -/
inductive House | na | senate
  deriving DecidableEq, Repr

/-! ## National Assembly, Art. 51 -/

/-- Art. 51(3), general seats. `none` is the Federal Capital. -/
def naGeneral : Option Province → Nat
  | some .balochistan => 16 | some .kp => 45 | some .punjab => 141 | some .sindh => 61
  | none => 3

/-- Art. 51(3), seats reserved for women. -/
def naWomen : Option Province → Nat
  | some .balochistan => 4 | some .kp => 10 | some .punjab => 32 | some .sindh => 14
  | none => 0

/-- Art. 51(4). -/
def naNonMuslim : Nat := 10

def sumUnits (f : Option Province → Nat) : Nat :=
  f (some .balochistan) + f (some .kp) + f (some .punjab) + f (some .sindh) + f none

/-- Art. 51(1): three hundred and thirty-six seats. -/
def naSeats : Nat := 336

/-- The table in Art. 51(3) and clause (4) add up to the total in clause (1). -/
theorem na_seats_consistent : sumUnits naGeneral + sumUnits naWomen + naNonMuslim = naSeats := by
  decide

/-! ## Senate, Art. 59 -/

/-- Art. 59(1): ninety-six members. -/
def senateSeats : Nat := 96

/-- Paragraphs (a), (c), (d), (e) and (f) of Art. 59(1) add up to ninety-six. -/
theorem senate_seats_consistent : 4 * 14 + (2 + 1 + 1) + 4 * 4 + 4 * 4 + 4 = senateSeats := by
  decide

def seats : House → Nat | .na => naSeats | .senate => senateSeats

/-- Total membership of the two Houses sitting jointly. -/
def jointSeats : Nat := naSeats + senateSeats

/-! ## Provincial Assemblies, Art. 106 -/

structure AssemblySeats where
  general : Nat
  women : Nat
  nonMuslim : Nat

def AssemblySeats.total (s : AssemblySeats) : Nat := s.general + s.women + s.nonMuslim

/-- Art. 106(1). -/
def paTable : Province → AssemblySeats
  | .balochistan => ⟨51, 11, 3⟩ | .kp => ⟨115, 26, 4⟩
  | .punjab => ⟨297, 66, 8⟩     | .sindh => ⟨130, 29, 9⟩

def paSeats (p : Province) : Nat := (paTable p).total

/-- The "Total" column printed in Art. 106(1) is correct. -/
theorem pa_totals : paSeats .balochistan = 65 ∧ paSeats .kp = 145 ∧
    paSeats .punjab = 371 ∧ paSeats .sindh = 168 := by decide

/-! ## Voting thresholds -/

/-- Art. 55(1), 72(4): majority of the members present and voting. -/
def MajorityVoting (ayes noes : Nat) : Prop := noes < ayes

/-- "Majority of the total membership", e.g. Arts. 91(4), 95(4). -/
def MajorityOfTotal (ayes total : Nat) : Prop := total < 2 * ayes

/-- "Not less than two-thirds of the total membership", e.g. Arts. 47(8), 239. -/
def TwoThirds (ayes total : Nat) : Prop := 2 * total ≤ 3 * ayes

/-- Art. 55(2), 61, 127: quorum is one-fourth of the total membership. -/
def Quorum (present total : Nat) : Prop := total ≤ 4 * present

/-- With the bare quorum of 84 present, 43 votes can decide an ordinary question. -/
theorem forty_three_can_decide : Quorum 84 naSeats ∧ MajorityVoting 43 (84 - 43) ∧
    ¬ Quorum 83 naSeats := by
  unfold Quorum MajorityVoting naSeats; omega

theorem twoThirds_na (v : Nat) : TwoThirds v naSeats ↔ 224 ≤ v := by
  unfold TwoThirds naSeats; omega

theorem twoThirds_senate (v : Nat) : TwoThirds v senateSeats ↔ 64 ≤ v := by
  unfold TwoThirds senateSeats; omega

theorem twoThirds_joint (v : Nat) : TwoThirds v jointSeats ↔ 288 ≤ v := by
  unfold TwoThirds jointSeats naSeats senateSeats; omega

end Pakistan
