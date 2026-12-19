/-
  Regimes — 경로별 성립 구간이 맞물리며 생기는 체제 전환
  (정규화 단위: F ≤ 40 ↔ σ ≤ 20 ↔ 관류 ≥ 10 ↔ 저산소 ≤ 20)

  1. 체제 전환 정리: 약한 힘에서는 촉진 경로 4개가 모두 작동하고 초자양변성은 0,
     강한 힘에서는 촉진 경로 4개가 모두 성립 구간을 벗어나고 초자양변성이 생긴다.
  2. 관류 이상(biphasic) 반응: 관류 10 이상에서는 관류가 줄수록 VEGF 경로로 이동이 빨라지고,
     관류 9 이하에서는 초자양변성이 생기며 VEGF 경로가 꺼진다.
-/
import OrthoExt
namespace Ortho

-- ── 촉진 경로 4개 (Force → Velocity, +) ───────────────────────────
def ranklPath := stressOfForce ≫ ranklOfStress ≫ osteoclastOfRankl ≫ resorptionOfOsteoclast ≫ velocityOfResorption
def pge2Path  := stressOfForce ≫ pge2OfStress ≫ ranklOfPge2 ≫ osteoclastOfRankl ≫ resorptionOfOsteoclast ≫ velocityOfResorption
def il1Path   := stressOfForce ≫ il1OfStress ≫ ranklOfIl1 ≫ osteoclastOfRankl ≫ resorptionOfOsteoclast ≫ velocityOfResorption
def vegfPath  := stressOfForce ≫ perfusionOfStress ≫ hypoxiaOfPerfusion ≫ hifOfHypoxia ≫ vegfOfHif ≫
                 osteoclastOfVegf ≫ resorptionOfOsteoclast ≫ velocityOfResorption
-- ── 억제 측 (Force → Hyalin) ───────────────────────────────────────
def hyalPath  := stressOfForce ≫ perfusionOfStress ≫ hyalinOfPerfusion

theorem ranklPath_pos : ranklPath.sign = .pos := rfl
theorem pge2Path_pos  : pge2Path.sign  = .pos := rfl
theorem il1Path_pos   : il1Path.sign   = .pos := rfl
theorem vegfPath_pos  : vegfPath.sign  = .pos := rfl

/-- 경로들의 성립 조건을 펼쳐 정수 부등식으로 바꾸는 simp 집합 -/
macro "unfold_paths" : tactic => `(tactic|
  simp only [ranklPath, pge2Path, il1Path, vegfPath, hyalPath, Mech.comp, Function.comp,
    stressOfForce, perfusionOfStress, hyalinOfPerfusion, hypoxiaOfPerfusion,
    ranklOfStress, pge2OfStress, il1OfStress, hifOfHypoxia,
    osteoclastOfRankl, resorptionOfOsteoclast, velocityOfResorption,
    ranklOfPge2, ranklOfIl1, vegfOfHif, osteoclastOfVegf,
    and_true, true_and] at *)

section light
variable (F : Force) (h : F.val ≤ 40)
include h

theorem light_rankl : ranklPath.cond F := by unfold_paths; omega
theorem light_pge2  : pge2Path.cond F  := by unfold_paths; omega
theorem light_il1   : il1Path.cond F   := by unfold_paths; omega
theorem light_vegf  : vegfPath.cond F  := by unfold_paths; omega
theorem light_noHyal : (hyalPath.f F).val = 0 := by
  show 10 - (30 - F.val * 100 / 200) = 0; omega
end light

section heavy
variable (F : Force) (h : 42 ≤ F.val)
include h

theorem heavy_rankl : ¬ ranklPath.cond F := by intro hc; unfold_paths; omega
theorem heavy_pge2  : ¬ pge2Path.cond F  := by intro hc; unfold_paths; omega
theorem heavy_il1   : ¬ il1Path.cond F   := by intro hc; unfold_paths; omega
theorem heavy_vegf  : ¬ vegfPath.cond F  := by intro hc; unfold_paths; omega
theorem heavy_hyal  : 0 < (hyalPath.f F).val := by
  show 0 < 10 - (30 - F.val * 100 / 200); omega
end heavy

/-- 체제 전환 정리 -/
theorem regime_switch :
    (∀ x y : Force, x.val ≤ 40 → y.val ≤ 40 → x ≤ y →
        (hyalPath.f x).val = 0 ∧ (hyalPath.f y).val = 0 ∧
        ranklPath.f x ≤ ranklPath.f y ∧ pge2Path.f x ≤ pge2Path.f y ∧
        il1Path.f x ≤ il1Path.f y ∧ vegfPath.f x ≤ vegfPath.f y) ∧
    (∀ F : Force, 42 ≤ F.val →
        0 < (hyalPath.f F).val ∧ ¬ ranklPath.cond F ∧ ¬ pge2Path.cond F ∧
        ¬ il1Path.cond F ∧ ¬ vegfPath.cond F) := by
  refine ⟨fun x y hx hy hxy => ?_, fun F h => ?_⟩
  · exact ⟨light_noHyal x hx, light_noHyal y hy,
      ranklPath.behaves x y (light_rankl x hx) (light_rankl y hy) hxy,
      pge2Path.behaves  x y (light_pge2 x hx)  (light_pge2 y hy)  hxy,
      il1Path.behaves   x y (light_il1 x hx)   (light_il1 y hy)   hxy,
      vegfPath.behaves  x y (light_vegf x hx)  (light_vegf y hy)  hxy⟩
  · exact ⟨heavy_hyal F h, heavy_rankl F h, heavy_pge2 F h, heavy_il1 F h, heavy_vegf F h⟩

-- ── 관류 이상 반응 ───────────────────────────────────────────────
/-- 관류 → 저산소 → HIF-1α → VEGF → 파골세포 → 골흡수 → 속도 (−) -/
def hypoxiaRoute := hypoxiaOfPerfusion ≫ hifOfHypoxia ≫ vegfOfHif ≫ osteoclastOfVegf ≫
                    resorptionOfOsteoclast ≫ velocityOfResorption
theorem hypoxiaRoute_neg : hypoxiaRoute.sign = .neg := rfl

theorem perfusion_biphasic :
    (∀ p q : Perfusion, 10 ≤ p.val → 10 ≤ q.val → p ≤ q →
        (hyalinOfPerfusion.f p).val = 0 ∧ (hyalinOfPerfusion.f q).val = 0 ∧
        hypoxiaRoute.f q ≤ hypoxiaRoute.f p) ∧
    (∀ p : Perfusion, p.val ≤ 9 →
        0 < (hyalinOfPerfusion.f p).val ∧ ¬ hypoxiaRoute.cond p) := by
  refine ⟨fun p q hp hq hpq => ?_, fun p hp => ?_⟩
  · have cp : hypoxiaRoute.cond p := by
      simp only [hypoxiaRoute, Mech.comp, Function.comp, hypoxiaOfPerfusion, hifOfHypoxia,
        vegfOfHif, osteoclastOfVegf, resorptionOfOsteoclast, velocityOfResorption,
        and_true, true_and]; omega
    have cq : hypoxiaRoute.cond q := by
      simp only [hypoxiaRoute, Mech.comp, Function.comp, hypoxiaOfPerfusion, hifOfHypoxia,
        vegfOfHif, osteoclastOfVegf, resorptionOfOsteoclast, velocityOfResorption,
        and_true, true_and]; omega
    refine ⟨?_, ?_, hypoxiaRoute.behaves p q cp cq hpq⟩
    · show 10 - p.val = 0; omega
    · show 10 - q.val = 0; omega
  · refine ⟨?_, ?_⟩
    · show 0 < 10 - p.val; omega
    · intro hc
      simp only [hypoxiaRoute, Mech.comp, Function.comp, hypoxiaOfPerfusion, hifOfHypoxia,
        vegfOfHif, osteoclastOfVegf, resorptionOfOsteoclast, velocityOfResorption,
        and_true, true_and] at hc; omega

end Ortho
