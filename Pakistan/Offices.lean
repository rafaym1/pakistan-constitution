import Pakistan.Basic
/-!
# Who may hold office, immunity, and removal
Arts. 41, 44, 47, 49, 62, 63, 91, 92, 95, 101, 130, 136, 223, 243, 248.
-/
namespace Pakistan

/-- Art. 63(1)(a)–(p). -/
inductive Disqualification
  | unsoundMind | insolvent | notCitizenOrForeignCitizen | officeOfProfit | statutoryBodyService
  | ajkDisqualified | convictedIdeologyOrIntegrity | convictedMoralTurpitude
  | dismissedMisconduct | removedMisconduct | recentPublicService | governmentContract
  | listedOfficeOfProfit | loanDefault | duesDefault | disqualifiedByLaw

/-- A person, described by the facts the Constitution asks about.
Fields marked *open* are evaluative terms the Constitution does not define. -/
structure Person where
  age : Nat
  muslim : Prop
  citizen : Prop
  /-- Enrolled as a voter in the place Art. 62(1)(b) or (c) requires. -/
  enrolled : House → Prop
  /-- *open*, 62(1)(d) -/
  goodCharacter : Prop
  /-- *open*, 62(1)(e) -/
  islamicKnowledgeAndPractice : Prop
  /-- *open*, 62(1)(f): sagacious, righteous, non-profligate, honest and ameen -/
  ameen : Prop
  /-- *open*, 62(1)(g) -/
  notAgainstPakistan : Prop
  /-- *open*, 62(2) -/
  goodMoralReputation : Prop
  disqualified : Disqualification → Prop

/-- Art. 62(1)(b), (c). -/
def minAge : House → Nat | .na => 25 | .senate => 30

/-- Arts. 62 and 63. -/
def QualifiedMember (h : House) (p : Person) : Prop :=
  p.citizen ∧ minAge h ≤ p.age ∧ p.enrolled h ∧ p.ameen ∧ p.notAgainstPakistan ∧
  (p.muslim → p.goodCharacter ∧ p.islamicKnowledgeAndPractice) ∧
  (¬ p.muslim → p.goodMoralReputation) ∧
  ∀ d, ¬ p.disqualified d

/-- Art. 41(2). -/
def QualifiedPresident (p : Person) : Prop := p.muslim ∧ 45 ≤ p.age ∧ QualifiedMember .na p

/-- Art. 91(3): one of the Muslim members of the National Assembly. -/
def QualifiedPM (p : Person) : Prop := p.muslim ∧ QualifiedMember .na p

/-- Art. 130(3): any member of the Provincial Assembly; Art. 113 imports Arts. 62 and 63. -/
def QualifiedCM (p : Person) : Prop := QualifiedMember .na p

/-- Art. 101(2); `resident` is registration and residence in the Province. -/
def QualifiedGovernor (p : Person) (resident : Prop) : Prop :=
  QualifiedMember .na p ∧ 35 ≤ p.age ∧ resident

/-- Arts. 49 and 60: the Chairman, who acts as President, need only be a senator. -/
def QualifiedActingPresident (p : Person) : Prop := QualifiedMember .senate p

/-- A non-Muslim may be neither President nor Prime Minister. -/
theorem nonMuslim_excluded (p : Person) (h : ¬ p.muslim) :
    ¬ QualifiedPresident p ∧ ¬ QualifiedPM p :=
  ⟨fun q => h q.1, fun q => h q.1⟩

/-- A model person: a non-Muslim of the given age who is otherwise unobjectionable. -/
def nonMuslimCitizen (age : Nat) : Person where
  age := age
  muslim := False
  citizen := True
  enrolled := fun _ => True
  goodCharacter := True
  islamicKnowledgeAndPractice := False
  ameen := True
  notAgainstPakistan := True
  goodMoralReputation := True
  disqualified := fun _ => False

/-- **The acting-President gap.** The qualifications in Art. 41(2) attach to *election* as
President. Under Art. 49 the Chairman of the Senate acts as President with only a senator's
qualifications, so a thirty-year-old non-Muslim may act as President but not be elected.
(Contrary argument: the Third Schedule oath of the President declares the maker a Muslim;
Art. 49 does not say whether an acting President takes it.) -/
theorem acting_president_gap :
    ∃ p, QualifiedActingPresident p ∧ ¬ QualifiedPresident p ∧ ¬ p.muslim ∧ p.age = 30 :=
  ⟨nonMuslimCitizen 30,
    ⟨trivial, Nat.le_refl _, trivial, trivial, trivial, False.elim, fun _ => trivial, fun _ => id⟩,
    fun h => h.1, id, rfl⟩

/-- The same person may be a Chief Minister: Art. 130(3) has no counterpart to "Muslim". -/
theorem nonMuslim_may_be_CM : ∃ p, QualifiedCM p ∧ ¬ p.muslim :=
  ⟨nonMuslimCitizen 25,
    ⟨trivial, Nat.le_refl _, trivial, trivial, trivial, False.elim, fun _ => trivial, fun _ => id⟩,
    id⟩

/-! ## Cabinet size, Arts. 92(1) and 130(6) -/

/-- Art. 92(1): at most eleven per cent of Parliament, Ministers of State included. -/
def FederalCabinetOK (n : Nat) : Prop := 100 * n ≤ 11 * jointSeats

theorem federal_cabinet_max (n : Nat) : FederalCabinetOK n ↔ n ≤ 47 := by
  unfold FederalCabinetOK jointSeats naSeats senateSeats; omega

/-- Art. 130(6): seventeen members or thirteen per cent of the Assembly, whichever is higher. -/
def ProvincialCabinetOK (p : Province) (n : Nat) : Prop := n ≤ 17 ∨ 100 * n ≤ 13 * paSeats p

theorem provincial_cabinet_max :
    (∀ n, ProvincialCabinetOK .balochistan n ↔ n ≤ 17) ∧
    (∀ n, ProvincialCabinetOK .kp n ↔ n ≤ 18) ∧
    (∀ n, ProvincialCabinetOK .punjab n ↔ n ≤ 48) ∧
    (∀ n, ProvincialCabinetOK .sindh n ↔ n ≤ 21) := by
  simp only [ProvincialCabinetOK, pa_totals.1, pa_totals.2.1, pa_totals.2.2.1, pa_totals.2.2.2]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> intro n <;> omega

/-- Punjab may lawfully have a larger cabinet than the Federation. -/
theorem punjab_cabinet_exceeds_federal :
    ∃ n, ProvincialCabinetOK .punjab n ∧ ¬ FederalCabinetOK n :=
  ⟨48, (provincial_cabinet_max.2.2.1 48).2 (by omega), by rw [federal_cabinet_max]; omega⟩

/-! ## Removing the Prime Minister and the President -/

/-- Art. 95(1): moved by at least twenty per cent of the total membership. -/
def NoConfidenceMovable (movers : Nat) : Prop := 20 * naSeats ≤ 100 * movers

/-- Art. 95(4). -/
def NoConfidencePasses (ayes : Nat) : Prop := MajorityOfTotal ayes naSeats

/-- Art. 95(2): voting day, counted from the day the resolution is moved. -/
def NoConfidenceDayOK (day : Nat) : Prop := 3 ≤ day ∧ day ≤ 7

theorem no_confidence_numbers (n : Nat) :
    (NoConfidenceMovable n ↔ 68 ≤ n) ∧ (NoConfidencePasses n ↔ 169 ≤ n) := by
  unfold NoConfidenceMovable NoConfidencePasses MajorityOfTotal naSeats; omega

/-- Art. 47(8): two-thirds of the total membership of Parliament at a joint sitting. -/
def RemovePresident (naVotes senateVotes : Nat) : Prop :=
  naVotes ≤ naSeats ∧ senateVotes ≤ senateSeats ∧ TwoThirds (naVotes + senateVotes) jointSeats

/-- The National Assembly can remove a President with no senator in favour. -/
theorem na_alone_can_remove_president : RemovePresident 288 0 := by
  unfold RemovePresident TwoThirds naSeats senateSeats jointSeats naSeats senateSeats; omega

/-- The Senate cannot do so without at least 192 members of the National Assembly. -/
theorem removal_needs_na (n s : Nat) (h : RemovePresident n s) : 192 ≤ n := by
  unfold RemovePresident TwoThirds naSeats senateSeats jointSeats naSeats senateSeats at h; omega

/-! ## Dissolution on advice, Arts. 58(1) and 112(1) -/

structure HeadOfGovernment where
  noConfidencePending : Bool
  noConfidencePassed : Bool
  resigned : Bool

/-- Explanation to Art. 58(1). -/
def pmMayAdviseDissolution (g : HeadOfGovernment) : Bool :=
  !g.noConfidencePending && !g.noConfidencePassed && !g.resigned

/-- Explanation to Art. 112(1): resignation is *not* mentioned. -/
def cmMayAdviseDissolution (g : HeadOfGovernment) : Bool :=
  !g.noConfidencePending && !g.noConfidencePassed

/-- Dissolution cannot be used to escape a pending no-confidence vote. -/
theorem no_escape_by_dissolution (g : HeadOfGovernment) (h : g.noConfidencePending = true) :
    pmMayAdviseDissolution g = false ∧ cmMayAdviseDissolution g = false := by
  simp [pmMayAdviseDissolution, cmMayAdviseDissolution, h]

/-- **Asymmetry.** A Prime Minister who has resigned may not advise dissolution; the text does
not say the same of a Chief Minister continuing under Art. 133. -/
theorem resigned_asymmetry :
    pmMayAdviseDissolution ⟨false, false, true⟩ = false ∧
    cmMayAdviseDissolution ⟨false, false, true⟩ = true := by decide

/-! ## Immunity, Arts. 248 and 243(7)–(9) -/

inductive Office
  | president | governor | primeMinister | federalMinister | ministerOfState
  | chiefMinister | provincialMinister
  /-- Field Marshal, Marshal of the Air Force or Admiral of the Fleet. -/
  | fiveStar
  deriving DecidableEq, Repr

inductive Phase
  | inOffice
  | after
  /-- After leaving office, while holding some other public office. -/
  | afterInPublicOffice
  deriving DecidableEq, Repr

/-- Art. 248(2) with the proviso to (3), and Art. 243(9) for five-star officers:
are criminal proceedings barred? -/
def criminalBar : Office → Phase → Bool
  | .president, .afterInPublicOffice | .fiveStar, .afterInPublicOffice => false
  | .president, _ | .fiveStar, _ => true
  | .governor, .inOffice => true
  | _, _ => false

/-- Exactly two offices keep the bar on prosecution after leaving office. -/
theorem lifelong_immunity (o : Office) :
    criminalBar o .after = true ↔ o = .president ∨ o = .fiveStar := by
  cases o <;> decide

/-- The Prime Minister and every Minister are never within the criminal bar; they have only
the protection for official acts in Art. 248(1). -/
theorem pm_not_within_criminal_bar (φ : Phase) : criminalBar .primeMinister φ = false := by
  cases φ <;> rfl

/-- **Treason and immunity.** Art. 6 declares high treason an offence by "any person", but
Art. 248(2) bars criminal proceedings "whatsoever". -/
def TreasonProsecutable (guilty : Prop) (o : Office) (φ : Phase) : Prop :=
  guilty ∧ criminalBar o φ = false

theorem treason_unprosecutable (guilty : Prop) :
    ¬ TreasonProsecutable guilty .president .after ∧
    ¬ TreasonProsecutable guilty .fiveStar .after := by
  simp [TreasonProsecutable, criminalBar]

/-- Art. 243(8): a five-star officer is removed "in the manner provided under Article 47". -/
def RemoveFiveStar := RemovePresident

/-- Removing a five-star officer takes 288 votes; removing the Prime Minister takes 169. -/
theorem fiveStar_harder_to_remove_than_pm (n s : Nat) (h : RemoveFiveStar n s) :
    288 ≤ n + s ∧ NoConfidencePasses 169 := by
  refine ⟨(twoThirds_joint _).1 h.2.2, ?_⟩
  unfold NoConfidencePasses MajorityOfTotal naSeats; omega

/-! ## Terms and double membership -/

/-- Art. 44(2): no more than two *consecutive* terms. `history` lists holders in order. -/
def PresidentialHistoryOK (history : List Nat) : Prop :=
  ∀ pre x post, history ≠ pre ++ [x, x, x] ++ post

/-- Art. 223(1): no person sits in more than one seat at a time. -/
def SingleSeat (seatsHeld : Nat) : Prop := seatsHeld ≤ 1

end Pakistan
