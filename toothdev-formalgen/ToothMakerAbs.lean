/-
  ToothMakerAbs — ToothMaker(Salazar-Ciudad & Jernvall 2010; Harjunmaa 2014)의 핵심 논리를
  상악 대구치 교두 배치로 단순화한 추상 모델

  ToothMaker에서 법랑결절(EK)은 활성인자가 문턱을 넘는 곳에 생기고, 기존 EK가 내보내는
  억제인자 범위 r 안에는 새 EK가 생기지 않는다. 그래서 한 교두 열에 들어가는 교두 수는
  열의 길이와 억제 범위의 비로 정해진다.

  추상화:
    * 협측 열(paracone, metacone) 길이 L, 설측 열(protocone, hypocone) 길이 Lₗ = L − 10
      (설측 원심의 hypocone이 가장 늦게, 가장 좁은 공간에서 형성됨)
    * 한 열의 교두 수 row(len, r) = [r ≤ len] + [2r ≤ len]  (열당 최대 2개)
    * 억제 범위 r: Act ↑ → r ↓, Inh ↑ → r ↑   [assumed]
      Di ↑ → r ↓  [assumed; 처음엔 r ↑로 두었으나 ToothMaker 스윕(Kendall τ = +0.72)에서 반대로 나와 수정]
    * 치배 길이 L: Egr ↑ → L ↑ [assumed],  억제 캐스케이드 균형 d → L = 60 + d [proved]
  기준값: L = 60, r = 25 → 협측 2 + 설측 2 = 4교두 (상악 제1대구치)
-/
import ToothDev
namespace FG

/-- 한 교두 열에 들어가는 교두 수 -/
def row (len r : Int) : Int := (if r ≤ len then 1 else 0) + (if 2 * r ≤ len then 1 else 0)

theorem row_mono_len {a b r : Int} (h : a ≤ b) : row a r ≤ row b r := by
  unfold row; split <;> split <;> split <;> split <;> omega

theorem row_anti_r {len r s : Int} (_hr : 0 < r) (h : r ≤ s) : row len s ≤ row len r := by
  unfold row; split <;> split <;> split <;> split <;> omega

/-- 상악 대구치 교두 수: 협측 열 + 설측 열 -/
def cusps (L r : Int) : Int := row L r + row (L - 10) r
def buccal (L r : Int) : Int := row L r
def lingual (L r : Int) : Int := row (L - 10) r

-- ── 물리량 ──
structure ActP      where val : Int deriving Repr, Inhabited   -- Act: 활성인자 자기활성
structure InhP      where val : Int deriving Repr, Inhabited   -- Inh: 억제 강도
structure DiP       where val : Int deriving Repr, Inhabited   -- Di: 억제인자 확산
structure EgrP      where val : Int deriving Repr, Inhabited   -- Egr: 상피 성장률
structure Range     where val : Int deriving Repr, Inhabited   -- 억제 범위 r
structure GermLen   where val : Int deriving Repr, Inhabited   -- 협측 열 길이 L
structure Cusps     where val : Int deriving Repr, Inhabited   -- 교두 수
instance : LE ActP    := ⟨fun a b => a.val ≤ b.val⟩
instance : LE InhP    := ⟨fun a b => a.val ≤ b.val⟩
instance : LE DiP     := ⟨fun a b => a.val ≤ b.val⟩
instance : LE EgrP    := ⟨fun a b => a.val ≤ b.val⟩
instance : LE Range   := ⟨fun a b => a.val ≤ b.val⟩
instance : LE GermLen := ⟨fun a b => a.val ≤ b.val⟩
instance : LE Cusps   := ⟨fun a b => a.val ≤ b.val⟩

-- ── [assumed] ToothMaker 파라미터 효과 (생존 가능한 파라미터 범위 안에서) ──
opaque rOfAct : ActP → Range
axiom rOfAct_ax : Behaves .neg (fun _ => True) rOfAct
def rangeOfAct : Mech ActP Range :=
  { name := "Act→Range", source := "Act ↑ → more EKs (Harjunmaa 2014; Couzens 2021; assumed)",
    cond := fun _ => True, f := rOfAct, sign := .neg, behaves := rOfAct_ax }

opaque rOfInh : InhP → Range
axiom rOfInh_ax : Behaves .pos (fun _ => True) rOfInh
def rangeOfInh : Mech InhP Range :=
  { name := "Inh→Range", source := "Inh sets inter-cusp spacing (seal ToothMaker models; assumed)",
    cond := fun _ => True, f := rOfInh, sign := .pos, behaves := rOfInh_ax }

opaque rOfDi : DiP → Range
axiom rOfDi_ax : Behaves .neg (fun _ => True) rOfDi
def rangeOfDi : Mech DiP Range :=
  { name := "Di→Range", source := "ToothMaker sweep: Di ↑ → more knots (τ = +0.72, validation/; assumed)",
    cond := fun _ => True, f := rOfDi, sign := .neg, behaves := rOfDi_ax }

opaque lOfEgr : EgrP → GermLen
axiom lOfEgr_ax : Behaves .pos (fun _ => True) lOfEgr
def lenOfEgr : Mech EgrP GermLen :=
  { name := "Egr→GermLen", source := "epithelial growth enlarges crown (assumed)",
    cond := fun _ => True, f := lOfEgr, sign := .pos, behaves := lOfEgr_ax }

-- ── [proved] ──
def lenOfBalance : Mech Balance GermLen where
  name := "Balance→GermLen"; source := "IC size, L = 60 + d (proved)"
  cond := fun _ => True
  f := fun d => ⟨60 + d.val⟩
  sign := .pos
  behaves := by intro x y _ _ h; have h' : x.val ≤ y.val := h; show 60 + x.val ≤ 60 + y.val; omega

/-- 기준 억제 범위 r₀ = 25에서 길이 → 교두 수 -/
def cuspsOfLen : Mech GermLen Cusps where
  name := "GermLen→Cusps"; source := "row packing at r₀ = 25 (proved)"
  cond := fun _ => True
  f := fun L => ⟨cusps L.val 25⟩
  sign := .pos
  behaves := by
    intro x y _ _ h; have h' : x.val ≤ y.val := h
    show row x.val 25 + row (x.val - 10) 25 ≤ row y.val 25 + row (y.val - 10) 25
    have := row_mono_len (r := 25) h'
    have := row_mono_len (r := 25) (show x.val - 10 ≤ y.val - 10 by omega)
    omega

/-- 기준 길이 L₀ = 60에서 억제 범위 → 교두 수 (r > 0) -/
def cuspsOfRange : Mech Range Cusps where
  name := "Range→Cusps"; source := "row packing at L₀ = 60 (proved)"
  cond := fun r => 0 < r.val
  f := fun r => ⟨cusps 60 r.val⟩
  sign := .neg
  behaves := by
    intro x y hx hy h
    have hx' : 0 < x.val := hx; have h' : x.val ≤ y.val := h
    show row 60 y.val + row (60 - 10) y.val ≤ row 60 x.val + row (60 - 10) x.val
    have := row_anti_r (len := 60) hx' h'
    have := row_anti_r (len := 60 - 10) hx' h'
    omega

-- ── 파라미터 → 교두 수 체인 ──
def actChain := rangeOfAct ≫ cuspsOfRange
def inhChain := rangeOfInh ≫ cuspsOfRange
def diChain  := rangeOfDi ≫ cuspsOfRange
def egrChain := lenOfEgr ≫ cuspsOfLen
def wntChain := activatorOfWnt10a ≫ balanceOfActivator ≫ lenOfBalance ≫ cuspsOfLen

theorem act_more_cusps  : actChain.sign = .pos := rfl
theorem inh_fewer_cusps : inhChain.sign = .neg := rfl
theorem di_more_cusps   : diChain.sign  = .pos := rfl
theorem egr_more_cusps  : egrChain.sign = .pos := rfl
theorem wnt_more_cusps  : wntChain.sign = .pos := rfl

-- ── 정리 ──
/-- 기준값은 4교두 상악 제1대구치 -/
theorem baseline_M1 : cusps 60 25 = 4 := by decide

/-- 설측 열이 먼저 줄어든다: 협측 열이 2개 미만이면 설측 열도 2개 미만 -/
theorem lingual_reduces_first (L r : Int) : buccal L r < 2 → lingual L r < 2 := by
  unfold buccal lingual row; split <;> split <;> split <;> split <;> omega

/-- 크기 경로의 차상교두 소실 구간: r = 25에서 50 ≤ L < 60 이면 정확히 3교두
    (협측 2 + 설측 1, 사라지는 것은 설측 원심의 hypocone) -/
theorem hypocone_loss_by_size (L : Int) (h₁ : 50 ≤ L) (h₂ : L < 60) :
    buccal L 25 = 2 ∧ lingual L 25 = 1 ∧ cusps L 25 = 3 := by
  unfold cusps buccal lingual row; split <;> split <;> split <;> split <;> omega

/-- 억제 경로의 차상교두 소실 구간: L = 60에서 25 < r ≤ 30 이면 정확히 3교두 -/
theorem hypocone_loss_by_inhibition (r : Int) (h₁ : 25 < r) (h₂ : r ≤ 30) :
    buccal 60 r = 2 ∧ lingual 60 r = 1 ∧ cusps 60 r = 3 := by
  unfold cusps buccal lingual row; split <;> split <;> split <;> split <;> omega

/-- 억제 캐스케이드와 합성: 균형 −10 ≤ d < 0 인 M2는 3교두(차상교두 소실) -/
theorem ic_M2_hypocone (d : Balance) (h₁ : -10 ≤ d.val) (h₂ : d.val < 0) :
    (cuspsOfLen.f (lenOfBalance.f d)).val = 3 := by
  show row (60 + d.val) 25 + row (60 + d.val - 10) 25 = 3
  unfold row; split <;> split <;> split <;> split <;> omega

/-- 교두 수가 줄어드는 어떤 경우에도(크기↓ 또는 억제↑) 4교두 다음 상태는 3교두이며,
    그때 남는 것은 협측 2개다: 4 → 3 전이에서 사라지는 교두는 항상 설측 -/
theorem first_loss_is_lingual (L r : Int) (_hr : 0 < r) (h : cusps L r = 3) :
    buccal L r = 2 ∧ lingual L r = 1 := by
  unfold cusps buccal lingual row at *; split at h <;> split at h <;> split at h <;> split at h <;>
    simp_all <;> omega

end FG
