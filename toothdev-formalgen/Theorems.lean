/-
  Theorems — 억제 캐스케이드 × 결손 문턱 × 교두 수에서 나오는 결과
-/
import ToothDev
namespace FG

/-- M2 크기, M3 크기, 결손 지표를 균형 d의 식으로 -/
abbrev m2 (d : Balance) := (m2OfBalance.f d).val
abbrev m3 (d : Balance) := (m3OfBalance.f d).val
abbrev m2Missing (d : Balance) := 0 < (m2Deficit.f (m2OfBalance.f d)).val
abbrev m3Missing (d : Balance) := 0 < (m3Deficit.f (m3OfBalance.f d)).val

/-- 1. 억제 캐스케이드의 중간 치아 규칙: M2는 M1과 M3의 평균 -/
theorem ic_middle_rule (d : Balance) : 2 * m2 d = 100 + m3 d := by
  show 2 * (100 + d.val) = 100 + (100 + 2 * d.val); omega

/-- 2. M2가 결손이면 M3도 반드시 결손 (결손은 뒤쪽 치아부터) -/
theorem m3_lost_first (d : Balance) : m2Missing d → m3Missing d := by
  show 0 < τ - (100 + d.val) → 0 < τ - (100 + 2 * d.val); unfold τ; omega

/-- 3. 결손 체제 지도 (M1 = 100은 항상 존재) -/
theorem regime_all_present (d : Balance) : ¬ m2Missing d ∧ ¬ m3Missing d ↔ -30 ≤ d.val := by
  show ¬ (0 < τ - (100 + d.val)) ∧ ¬ (0 < τ - (100 + 2 * d.val)) ↔ _; unfold τ; omega

theorem regime_m3_only (d : Balance) : ¬ m2Missing d ∧ m3Missing d ↔ -60 ≤ d.val ∧ d.val < -30 := by
  show ¬ (0 < τ - (100 + d.val)) ∧ 0 < τ - (100 + 2 * d.val) ↔ _; unfold τ; omega

theorem regime_m2_m3 (d : Balance) : m2Missing d ∧ m3Missing d ↔ d.val < -60 := by
  show 0 < τ - (100 + d.val) ∧ 0 < τ - (100 + 2 * d.val) ↔ _; unfold τ; omega

/-- M2만 결손이고 M3는 있는 경우는 존재하지 않는다 -/
theorem no_m2_only (d : Balance) : ¬ (m2Missing d ∧ ¬ m3Missing d) := by
  intro ⟨h2, h3⟩; exact h3 (m3_lost_first d h2)

/-- 4. 교두 경사: 균형이 음수(사람형)면 M1(4교두) ≥ M2 ≥ M3 -/
theorem cusp_gradient (d : Balance) (h : d.val ≤ 0) :
    (m3Cusps.f (m3OfBalance.f d)).val ≤ (m2Cusps.f (m2OfBalance.f d)).val ∧
    (m2Cusps.f (m2OfBalance.f d)).val ≤ 4 := by
  show (100 + 2 * d.val) / 25 ≤ (100 + d.val) / 25 ∧ (100 + d.val) / 25 ≤ 4; omega

/-- 약한 음의 균형(−25 ≤ d < 0)에서 M2는 정확히 3교두(차상교두 감소), M3는 3교두 이하 -/
theorem hypocone_reduction (d : Balance) (h₁ : -25 ≤ d.val) (h₂ : d.val < 0) :
    (m2Cusps.f (m2OfBalance.f d)).val = 3 ∧ (m3Cusps.f (m3OfBalance.f d)).val ≤ 3 := by
  show (100 + d.val) / 25 = 3 ∧ (100 + 2 * d.val) / 25 ≤ 3; omega

-- ── 5. 유전자 체인 (합성만으로 인증) ─────────────────────────────────
def wntToM3Deficit  := activatorOfWnt10a ≫ balanceOfActivator ≫ m3OfBalance ≫ m3Deficit
def pax9ToM3Deficit := activatorOfPax9 ≫ balanceOfActivator ≫ m3OfBalance ≫ m3Deficit
def edaToM3Deficit  := activatorOfEda ≫ balanceOfActivator ≫ m3OfBalance ≫ m3Deficit
def sostToM3Deficit := inhibitorOfSostdc1 ≫ balanceOfInhibitor ≫ m3OfBalance ≫ m3Deficit
def wntToM3Cusps    := activatorOfWnt10a ≫ balanceOfActivator ≫ m3OfBalance ≫ m3Cusps
def sostToM3Cusps   := inhibitorOfSostdc1 ≫ balanceOfInhibitor ≫ m3OfBalance ≫ m3Cusps

theorem wnt_protects   : wntToM3Deficit.sign  = .neg := rfl  -- WNT10A 기능 ↑ → M3 결손 지표 ↓
theorem pax9_protects  : pax9ToM3Deficit.sign = .neg := rfl
theorem eda_protects   : edaToM3Deficit.sign  = .neg := rfl
theorem sost_risk      : sostToM3Deficit.sign = .pos := rfl  -- 엑토딘 ↑ → M3 결손 지표 ↑
theorem wnt_cusps      : wntToM3Cusps.sign    = .pos := rfl
theorem sost_cusps     : sostToM3Cusps.sign   = .neg := rfl

/-- WNT10A 기능이 낮아질수록 M3 결손 지표는 커진다 -/
theorem wnt_loss_raises_m3_deficit (x y : Wnt10a) (hxy : x ≤ y) :
    wntToM3Deficit.f y ≤ wntToM3Deficit.f x :=
  wntToM3Deficit.behaves x y ⟨⟨⟨trivial, trivial⟩, trivial⟩, trivial⟩
    ⟨⟨⟨trivial, trivial⟩, trivial⟩, trivial⟩ hxy

/-- 어떤 WNT10A 변이든 M2를 결손시킨다면 M3도 결손시킨다 -/
theorem wnt_variant_m3_first (w : Wnt10a) :
    m2Missing (balanceOfActivator.f (activatorOfWnt10a.f w)) →
    m3Missing (balanceOfActivator.f (activatorOfWnt10a.f w)) :=
  m3_lost_first _

end FG
