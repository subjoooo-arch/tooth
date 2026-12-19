/-
  OrthoMech — 교정적 치아이동 메커니즘 라이브러리

  수치는 단위를 정규화한 예시값이다(임상 수치 아님).
    * 치근 면적 A = 200, PDL 응력 σ = F·100 / A
    * 기준 관류 P₀ = 30, 관류 P = P₀ − σ
    * 임계 관류 P_crit = 10 → σ > 20 이면 초자양변성(hyalinization) 시작
  [proved]  : 정의된 함수에 대해 Lean이 직접 증명한 메커니즘
  [assumed] : 문헌의 정성적 주장을 axiom으로 둔 메커니즘 (Lean은 이 가정 아래의 결론만 검증)
-/
import OrthoCore
namespace Ortho

-- ── 물리량 (objects) ───────────────────────────────────────────────
structure Force       where val : Nat deriving Repr, Inhabited   -- 교정력
structure MFRatio     where val : Nat deriving Repr, Inhabited   -- 모멘트/힘 비 (mm)
structure PDLStress   where val : Nat deriving Repr, Inhabited   -- 압박측 PDL 최대 응력
structure Perfusion   where val : Nat deriving Repr, Inhabited   -- PDL 모세혈관 관류
structure Hyalin      where val : Nat deriving Repr, Inhabited   -- 초자양변성 범위
structure RANKLRatio  where val : Nat deriving Repr, Inhabited   -- RANKL/OPG 비
structure Osteoclast  where val : Nat deriving Repr, Inhabited   -- 파골세포 활성
structure Resorption  where val : Nat deriving Repr, Inhabited   -- 직접(frontal) 골흡수 속도
structure Velocity    where val : Nat deriving Repr, Inhabited   -- 치아이동 속도
structure Tension     where val : Nat deriving Repr, Inhabited   -- 긴장측 PDL 변형률
structure Osteoblast  where val : Nat deriving Repr, Inhabited   -- 조골세포 활성
structure Deposition  where val : Nat deriving Repr, Inhabited   -- 골침착 속도
structure RootResorp  where val : Nat deriving Repr, Inhabited   -- 치근흡수 위험
structure Perforation where val : Nat deriving Repr, Inhabited   -- 피질골 천공(MOP) 강도

instance : LE Force       := ⟨fun a b => a.val ≤ b.val⟩
instance : LE MFRatio     := ⟨fun a b => a.val ≤ b.val⟩
instance : LE PDLStress   := ⟨fun a b => a.val ≤ b.val⟩
instance : LE Perfusion   := ⟨fun a b => a.val ≤ b.val⟩
instance : LE Hyalin      := ⟨fun a b => a.val ≤ b.val⟩
instance : LE RANKLRatio  := ⟨fun a b => a.val ≤ b.val⟩
instance : LE Osteoclast  := ⟨fun a b => a.val ≤ b.val⟩
instance : LE Resorption  := ⟨fun a b => a.val ≤ b.val⟩
instance : LE Velocity    := ⟨fun a b => a.val ≤ b.val⟩
instance : LE Tension     := ⟨fun a b => a.val ≤ b.val⟩
instance : LE Osteoblast  := ⟨fun a b => a.val ≤ b.val⟩
instance : LE Deposition  := ⟨fun a b => a.val ≤ b.val⟩
instance : LE RootResorp  := ⟨fun a b => a.val ≤ b.val⟩
instance : LE Perforation := ⟨fun a b => a.val ≤ b.val⟩

-- ── [proved] 역학·혈류 메커니즘 ─────────────────────────────────────
/-- M1 힘 → PDL 응력: σ = F·100/A -/
def stressOfForce : Mech Force PDLStress where
  name := "Force→PDLStress"; source := "σ = F/A (proved)"
  cond := fun _ => True
  f := fun F => ⟨F.val * 100 / 200⟩
  sign := .pos
  behaves := by
    intro x y _ _ h
    show x.val * 100 / 200 ≤ y.val * 100 / 200
    have h' : x.val ≤ y.val := h
    omega

/-- M2 응력 → 관류: P = 30 − σ (모세혈관 압박) -/
def perfusionOfStress : Mech PDLStress Perfusion where
  name := "PDLStress→Perfusion"; source := "capillary compression (proved)"
  cond := fun _ => True
  f := fun s => ⟨30 - s.val⟩
  sign := .neg
  behaves := by
    intro x y _ _ h
    show 30 - y.val ≤ 30 - x.val
    have h' : x.val ≤ y.val := h
    omega

/-- M3 관류 → 초자양변성: H = 10 − P (임계 관류 이하에서만 양수) -/
def hyalinOfPerfusion : Mech Perfusion Hyalin where
  name := "Perfusion→Hyalin"; source := "ischemic necrosis below P_crit (proved)"
  cond := fun _ => True
  f := fun p => ⟨10 - p.val⟩
  sign := .neg
  behaves := by
    intro x y _ _ h
    show 10 - y.val ≤ 10 - x.val
    have h' : x.val ≤ y.val := h
    omega

/-- M4 힘 → 긴장측 변형률 -/
def tensionOfForce : Mech Force Tension where
  name := "Force→Tension"; source := "PDL fibre stretch, linear (proved)"
  cond := fun _ => True
  f := fun F => ⟨F.val * 100 / 200⟩
  sign := .pos
  behaves := by
    intro x y _ _ h
    show x.val * 100 / 200 ≤ y.val * 100 / 200
    have h' : x.val ≤ y.val := h
    omega

/-- M5 직접 골흡수 → 이동 속도 (흡수된 만큼 이동) -/
def velocityOfResorption : Mech Resorption Velocity where
  name := "Resorption→Velocity"; source := "V = frontal resorption rate (proved)"
  cond := fun _ => True
  f := fun r => ⟨r.val⟩
  sign := .pos
  behaves := by intro x y _ _ h; exact h

-- ── [assumed] 생물학 메커니즘 (문헌 가정) ───────────────────────────
opaque ranklOf : PDLStress → RANKLRatio
/-- 생리적 범위(σ ≤ 20, 초자양변성 이전)에서 압박 → RANKL/OPG ↑ -/
axiom ranklOf_ax : Behaves .pos (fun s : PDLStress => s.val ≤ 20) ranklOf
def ranklOfStress : Mech PDLStress RANKLRatio :=
  { name := "PDLStress→RANKL", source := "compression ↑RANKL/OPG (Kanzaki 2002; assumed)",
    cond := fun s => s.val ≤ 20, f := ranklOf, sign := .pos, behaves := ranklOf_ax }

opaque oclOf : RANKLRatio → Osteoclast
axiom oclOf_ax : Behaves .pos (fun _ => True) oclOf
def osteoclastOfRankl : Mech RANKLRatio Osteoclast :=
  { name := "RANKL→Osteoclast", source := "RANK–RANKL osteoclastogenesis (assumed)",
    cond := fun _ => True, f := oclOf, sign := .pos, behaves := oclOf_ax }

opaque resOf : Osteoclast → Resorption
axiom resOf_ax : Behaves .pos (fun _ => True) resOf
def resorptionOfOsteoclast : Mech Osteoclast Resorption :=
  { name := "Osteoclast→Resorption", source := "frontal resorption (assumed)",
    cond := fun _ => True, f := resOf, sign := .pos, behaves := resOf_ax }

opaque lagOf : Hyalin → Velocity
axiom lagOf_ax : Behaves .neg (fun _ => True) lagOf
def velocityOfHyalin : Mech Hyalin Velocity :=
  { name := "Hyalin→Velocity", source := "lag phase / undermining resorption (Reitan; assumed)",
    cond := fun _ => True, f := lagOf, sign := .neg, behaves := lagOf_ax }

opaque rrOfStress : PDLStress → RootResorp
axiom rrOfStress_ax : Behaves .pos (fun _ => True) rrOfStress
def rootResOfStress : Mech PDLStress RootResorp :=
  { name := "PDLStress→RootResorp", source := "heavy force ↑ OIIRR (assumed)",
    cond := fun _ => True, f := rrOfStress, sign := .pos, behaves := rrOfStress_ax }

opaque rrOfHyalin : Hyalin → RootResorp
axiom rrOfHyalin_ax : Behaves .pos (fun _ => True) rrOfHyalin
def rootResOfHyalin : Mech Hyalin RootResorp :=
  { name := "Hyalin→RootResorp", source := "hyalinized zone removal hits cementum (assumed)",
    cond := fun _ => True, f := rrOfHyalin, sign := .pos, behaves := rrOfHyalin_ax }

opaque oblOf : Tension → Osteoblast
/-- 생리적 신장(ε ≤ 40)에서만 조골 반응 증가 -/
axiom oblOf_ax : Behaves .pos (fun e : Tension => e.val ≤ 40) oblOf
def osteoblastOfTension : Mech Tension Osteoblast :=
  { name := "Tension→Osteoblast", source := "stretch → osteoblast differentiation (assumed)",
    cond := fun e => e.val ≤ 40, f := oblOf, sign := .pos, behaves := oblOf_ax }

opaque depOf : Osteoblast → Deposition
axiom depOf_ax : Behaves .pos (fun _ => True) depOf
def depositionOfOsteoblast : Mech Osteoblast Deposition :=
  { name := "Osteoblast→Deposition", source := "bone apposition (assumed)",
    cond := fun _ => True, f := depOf, sign := .pos, behaves := depOf_ax }

opaque peakOf : MFRatio → PDLStress
/-- 힘 고정 시, M/F가 병진 영역(≤10)까지 커질수록 치경부 응력 집중 ↓ -/
axiom peakOf_ax : Behaves .neg (fun m : MFRatio => m.val ≤ 10) peakOf
def peakStressOfMF : Mech MFRatio PDLStress :=
  { name := "MF→PDLStress", source := "M/F ↑ → uniform stress, less tipping (Burstone; assumed)",
    cond := fun m => m.val ≤ 10, f := peakOf, sign := .neg, behaves := peakOf_ax }

-- ── 확장(mutation: addition) ────────────────────────────────────────
opaque rapOf : Perforation → RANKLRatio
axiom rapOf_ax : Behaves .pos (fun _ => True) rapOf
def ranklOfPerforation : Mech Perforation RANKLRatio :=
  { name := "Perforation→RANKL", source := "regional acceleratory phenomenon (Teixeira 2010; assumed)",
    cond := fun _ => True, f := rapOf, sign := .pos, behaves := rapOf_ax }

end Ortho
