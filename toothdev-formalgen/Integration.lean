/-
  Integration — 패터닝 캐스케이드(개시 순서) × power cascade(개시 후 거듭제곱 성장) (ToothMaker 검증 반영)

  가정
    * 개시 순서 (패터닝 캐스케이드): paracone t=0 → protocone t=1 → metacone t=2 → hypocone t=3
      (사람 상악 대구치에서 보고된 발생·석회화 순서)
    * 성장 종료 시점 T = 4. 교두는 t < T 일 때만 형성된다.
    * 최종 교두 크기 = g · (T − t)^β, β = 2 (power cascade의 거듭제곱 성장, 예시 지수)
    * 협측 교두 성장률 g_B, 설측 교두 성장률 g_L (생물학적 실체는 미정, 아래 검증 메모 참고)
  관찰 (사람 상악 제1대구치): protocone > paracone > metacone > hypocone
-/
import ToothMakerAbs
namespace FG

def T : Nat := 4
def grow (g t : Nat) : Nat := g * (T - t) ^ 2

def paracone  (gB : Nat) := grow gB 0   -- = 16 gB
def protocone (gL : Nat) := grow gL 1   -- =  9 gL
def metacone  (gB : Nat) := grow gB 2   -- =  4 gB
def hypocone  (gL : Nat) := grow gL 3   -- =  1 gL

/-- 관찰된 크기 순서 -/
def humanOrder (gB gL : Nat) : Prop :=
  paracone gB < protocone gL ∧ metacone gB < paracone gB ∧ hypocone gL < metacone gB

/-- 1. 편향이 없으면(g_L = g_B) 개시 순서와 power cascade만으로는 관찰 순서가 나오지 않는다 -/
theorem no_bias_fails (g : Nat) : ¬ humanOrder g g := by
  unfold humanOrder paracone protocone metacone hypocone grow T
  simp only [Nat.reduceSub, Nat.reducePow]; omega

/-- 2. 관찰 순서가 나오기 위한 필요충분조건: 16·g_B < 9·g_L 이고 g_L < 4·g_B
       즉 설측 성장률이 협측의 16/9배 초과 4배 미만이어야 한다 -/
theorem human_order_iff (gB gL : Nat) (hB : 0 < gB) :
    humanOrder gB gL ↔ 16 * gB < 9 * gL ∧ gL < 4 * gB := by
  unfold humanOrder paracone protocone metacone hypocone grow T
  simp only [Nat.reduceSub, Nat.reducePow]; omega

/-- 그런 값이 실제로 존재한다 (예: g_B = 9, g_L = 20) -/
theorem human_order_witness : humanOrder 9 20 :=
  (human_order_iff 9 20 (by decide)).2 (by decide)

/-- 3. 설측 편향이 너무 크면(g_L ≥ 4·g_B) hypocone이 metacone보다 커진다 -/
theorem too_much_bias (gB gL : Nat) (h : 4 * gB ≤ gL) : metacone gB ≤ hypocone gL := by
  unfold metacone hypocone grow T; simp only [Nat.reduceSub, Nat.reducePow]; omega

/-- 4. 성장 기간이 줄어 T가 3 이하가 되면 가장 늦게 개시하는 hypocone이 먼저 사라진다
       (개시 시점 t ≥ T 인 교두는 형성되지 않음) -/
def forms (t Tend : Nat) : Prop := t < Tend
theorem shorter_growth_drops_hypocone (Tend : Nat) (h₁ : 3 ≤ Tend) (h₂ : Tend ≤ 3) :
    forms 0 Tend ∧ forms 1 Tend ∧ forms 2 Tend ∧ ¬ forms 3 Tend := by
  unfold forms; omega

/-- 어떤 성장 기간에서든 hypocone이 형성되면 나머지 세 교두도 형성된다 -/
theorem hypocone_implies_others (Tend : Nat) (h : forms 3 Tend) :
    forms 0 Tend ∧ forms 1 Tend ∧ forms 2 Tend := by
  unfold forms at *; omega

-- ── 일반화: 시간 가중치 w(t)가 무엇이든 ──
/-- 크기 = 성장률 × 시간 가중치 w(t). w는 늦게 개시할수록 작다(w₁ < w₀)는 것만 가정.
    β 값이나 개시 간격과 무관하게, 편향이 없으면(g_L = g_B) 늦게 생긴 protocone은
    먼저 생긴 paracone보다 작다. -/
theorem timing_only_fails (g w₀ w₁ : Nat) (hg : 0 < g) (hw : w₁ < w₀) : g * w₁ < g * w₀ :=
  Nat.mul_lt_mul_of_pos_left hw hg

/-- 일반 조건: protocone > paracone 이고 hypocone < metacone 이려면
    g_B·w₀ < g_L·w₁ 이고 g_L·w₃ < g_B·w₂ 이어야 한다 (정의 그대로의 필요충분조건) -/
def humanOrderW (gB gL w₀ w₁ w₂ w₃ : Nat) : Prop :=
  gB * w₀ < gL * w₁ ∧ gB * w₂ < gB * w₀ ∧ gL * w₃ < gB * w₂

/-- 보정 예시 (ToothMaker에서 추정): 유효 지수 β ≈ 0.18, 개시 paracone 2000 → protocone 3000 →
    metacone 12000 → hypocone 13000, T = 14000. 가중치 w = 1000·(T − t + 500)^0.18 을 정수로 반올림하면
    (5463, 5382, 4089, 3730). 이때 필요한 설측 우위는 1.015 < g_L/g_B < 1.097.
    설측 5% 우위(g_B = 1000, g_L = 1050)면 사람 순서가 성립한다. -/
theorem calibrated_example : humanOrderW 1000 1050 5463 5382 4089 3730 := by
  unfold humanOrderW; decide

/-- 같은 가중치에서 설측 우위가 1%뿐이면 protocone이 paracone을 넘지 못한다 -/
theorem calibrated_too_small : ¬ humanOrderW 1000 1010 5463 5382 4089 3730 := by
  unfold humanOrderW; decide

/-- 설측 우위가 10%면 hypocone이 metacone보다 커진다 -/
theorem calibrated_too_large : ¬ humanOrderW 1000 1100 5463 5382 4089 3730 := by
  unfold humanOrderW; decide

-- ── 개시 순서를 바꾸면? ──
/-- protocone이 먼저 개시하는 순서(protocone t=0 → paracone t=1 → metacone t=2 → hypocone t=3)라면
    설측 편향 없이도(g_L = g_B) 관찰 순서가 나온다.
    사람 상악 대구치는 paracone이 먼저이므로(문헌) 이 경로는 사람에게 해당하지 않는다. -/
def humanOrderProtoFirst (gB gL : Nat) : Prop :=
  grow gB 1 < grow gL 0 ∧ grow gB 2 < grow gB 1 ∧ grow gL 3 < grow gB 2
theorem proto_first_no_bias_needed (g : Nat) (hg : 0 < g) : humanOrderProtoFirst g g := by
  unfold humanOrderProtoFirst grow T; simp only [Nat.reduceSub, Nat.reducePow]; omega

/- ToothMaker 검증 메모 (validation/VALIDATION.md):
   * 처음에는 ToothMaker의 설측 편향 Lbi가 g_L을 키운다고 가정했으나(Lbi → g_L, +),
     4교두 후보 68개에서 Lbi/Bbi와 설측/협측 면적비의 상관은 음(τ = −0.23)이었다.
     근거가 없어 이 연결을 라이브러리에서 뺐다. g_L의 생물학적 실체는 열린 문제로 남는다.
   * paracone이 먼저 개시하는 후보 11개에서 protocone/paracone 면적비와 가장 강하게 연관된
     파라미터는 Egr(τ = +0.38)와 Da(+0.35)였다 (표본이 작아 약한 근거). -/

end FG
