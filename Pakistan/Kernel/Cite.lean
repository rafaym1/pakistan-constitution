/- Adapted from Leanvidhan (https://github.com/Kuberwastaken/leanvidhan), Copyright 2026 Kuber Mehta,
Apache License 2.0: see LICENSES/. Changed here: merged two files; no dates; reads the article's
number directly, so no unsafe evaluation is needed. -/
import Lean
import Pakistan.Kernel.Text
/-!
# Quotations that cannot be wrong

    cite no_court : art239 says "no court shall have jurisdiction"

defines a theorem saying those words stand in Article 239. If they do not, the file does not
compile. The search that finds the position is not trusted; the kernel re-checks the position.
-/
open Lean Elab Command Meta Term

namespace Pakistan

partial def encodeBytes (b : ByteArray) (lo hi : Nat) : Nat :=
  if hi ≤ lo then 0
  else if hi = lo + 1 then (b.get! lo).toNat
  else
    let mid := (lo + hi) / 2
    encodeBytes b lo mid + (encodeBytes b mid hi) <<< (8 * (mid - lo))

partial def decodeBytes (n c : Nat) (out : ByteArray) : ByteArray :=
  if n = 0 then out
  else if n = 1 then out.push (UInt8.ofNat c)
  else
    let h := n / 2
    decodeBytes (n - h) (c >>> (8 * h)) (decodeBytes h (c % (1 <<< (8 * h))) out)

/-- The words of a text, for people. -/
def Text.words (t : Text) : String :=
  (String.fromUTF8? (decodeBytes t.len t.code .empty)).getD "(not utf-8)"

def mkText (s : String) : Text := let b := s.toUTF8; ⟨b.size, encodeBytes b 0 b.size⟩

elab:max "law!" s:str : term => do
  let t := mkText s.getString
  return mkApp2 (mkConst ``Text.mk) (mkNatLit t.len) (mkNatLit t.code)

/-- The words `q` stand in the text `t`. -/
def Says (t q : Text) : Prop := ∃ i, t.has i q = true

/-- What a citation means in bytes. -/
theorem Says.bytes {t q : Text} (h : Says t q) : ∃ i, (t.bytes.drop i).take q.len = q.bytes :=
  let ⟨i, hi⟩ := h; ⟨i, Text.has_sound hi⟩

def findBytes (hay needle : ByteArray) : Option Nat := Id.run do
  if needle.size > hay.size then return none
  for i in [0:hay.size - needle.size + 1] do
    let mut ok := true
    for j in [0:needle.size] do
      if hay.get! (i + j) != needle.get! j then ok := false; break
    if ok then return some i
  return none

/-- The literal a `def … : Text := law!"…"` was defined as. -/
def literalText? (n : Name) : CoreM (Option Text) := do
  let some v := (← getConstInfo n).value? | return none
  match v.getAppFnArgs with
  | (``Text.mk, #[l, c]) => return do some ⟨← l.nat?, ← c.nat?⟩
  | _ => return none

syntax (docComment)? "cite " ident " : " ident " says " str : command

elab_rules : command
  | `($[$doc:docComment]? cite $n : $a says $q) => do
    let an ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo a
    let some t ← liftCoreM <| literalText? an | throwErrorAt a "not the text of an article"
    if q.getString.utf8ByteSize < 12 then throwErrorAt q "too short to identify the passage"
    let some i := findBytes t.words.toUTF8 q.getString.toUTF8
      | throwErrorAt q "these words are not in {an}"
    let i := Syntax.mkNumLit (toString i)
    elabCommand (← `($[$doc:docComment]? theorem $n : Says $a (law!$q) := ⟨$i, by decide +kernel⟩))

/-! ## Words that are *not* there -/

/-- The words `q` stand nowhere in the text `t`. -/
def Lacks (t q : Text) : Prop := ∀ i, t.has i q = false

def Text.lacks (t q : Text) : Bool := (List.range (t.len + 1)).all fun i => !t.has i q

theorem lacks_sound {t q : Text} (h : t.lacks q = true) : Lacks t q := by
  intro i
  by_cases hi : i < t.len + 1
  · have := List.all_eq_true.1 h i (List.mem_range.2 hi)
    simpa using this
  · cases hb : Nat.ble (i + q.len) t.len with
    | true => have := Nat.le_of_ble_eq_true hb; omega
    | false => simp [Text.has, hb]

/-- What an absence means: the text does not have the quotation in it at any place. -/
theorem Lacks.not_says {t q : Text} (h : Lacks t q) : ¬ Says t q := by
  rintro ⟨i, hi⟩; rw [h i] at hi; cases hi

syntax (docComment)? "absent " ident " : " ident " lacks " str : command

macro_rules
  | `($[$doc:docComment]? absent $n : $a lacks $q) =>
    `($[$doc:docComment]? theorem $n : Lacks $a (law!$q) := lacks_sound (by decide +kernel))

end Pakistan
