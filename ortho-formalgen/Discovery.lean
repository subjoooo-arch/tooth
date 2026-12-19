/-
  Discovery — 경쟁 경로(Force → Velocity)에서 나오는 "최적 교정력 구간"
  체인 생성기가 찾은 부호 충돌 쌍을 바탕으로, 두 경로가 각각 작동하는 힘의 구간을 증명한다.
  (수치는 OrthoMech의 정규화 예시값 기준: F ≤ 40 ↔ σ ≤ 20)
-/
import OrthoMech
namespace Ortho

/-- 흡수 경로: 힘 → 응력 → RANKL → 파골세포 → 골흡수 → 속도 (+) -/
def fastPath := stressOfForce ≫ ranklOfStress ≫ osteoclastOfRankl ≫ resorptionOfOsteoclast ≫ velocityOfResorption
/-- 허혈 경로: 힘 → 응력 → 관류 → 초자양변성 (+, 이후 속도에는 −) -/
def hyalinPath := stressOfForce ≫ perfusionOfStress ≫ hyalinOfPerfusion

/-- 약한 힘(F ≤ 40)에서는 초자양변성이 생기지 않는다 -/
theorem no_hyalin_of_light (F : Force) (h : F.val ≤ 40) : (hyalinPath.f F).val = 0 := by
  show 10 - (30 - F.val * 100 / 200) = 0
  omega

/-- 강한 힘(F ≥ 42)에서는 초자양변성이 반드시 생긴다 -/
theorem hyalin_of_heavy (F : Force) (h : 42 ≤ F.val) : 0 < (hyalinPath.f F).val := by
  show 0 < 10 - (30 - F.val * 100 / 200)
  omega

/-- 약한 힘 구간은 흡수 경로의 성립 조건 안에 있다 -/
theorem light_in_fastPath_domain (F : Force) (h : F.val ≤ 40) : fastPath.cond F := by
  refine ⟨⟨⟨⟨trivial, ?_⟩, trivial⟩, trivial⟩, trivial⟩
  show F.val * 100 / 200 ≤ 20
  omega

/-- 강한 힘(F ≥ 42)은 흡수 경로의 성립 조건을 벗어난다 -/
theorem heavy_outside_fastPath_domain (F : Force) (h : 42 ≤ F.val) : ¬ fastPath.cond F := by
  intro hc
  have h2 : F.val * 100 / 200 ≤ 20 := hc.1.1.1.2
  omega

/-- 최적 교정력 구간 정리:
    0 ≤ F ≤ 40 에서는 초자양변성이 0이고, 힘을 키울수록 이동 속도가 단조 증가한다. -/
theorem optimal_force_window (x y : Force) (hx : x.val ≤ 40) (hy : y.val ≤ 40) (hxy : x ≤ y) :
    (hyalinPath.f x).val = 0 ∧ (hyalinPath.f y).val = 0 ∧ fastPath.f x ≤ fastPath.f y :=
  ⟨no_hyalin_of_light x hx, no_hyalin_of_light y hy,
   fastPath.behaves x y (light_in_fastPath_domain x hx) (light_in_fastPath_domain y hy) hxy⟩

end Ortho
