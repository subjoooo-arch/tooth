/-
  Integration — 패터닝 캐스케이드(개시 순서) × power cascade(개시 후 거듭제곱 성장) × ToothMaker(Lbi)

  가정
    * 개시 순서 (패터닝 캐스케이드): paracone t=0 → protocone t=1 → metacone t=2 → hypocone t=3
      (사람 상악 대구치에서 흔히 보고되는 순서. 개체 변이 있음)
    * 성장 종료 시점 T = 4. 교두는 t < T 일 때만 형성된다.
    * 최종 교두 크기 = g · (T − t)^β, β = 2 (power cascade의 거듭제곱 성장, 예시 지수)
    * 협측 교두 성장률 g_B, 설측 교두 성장률 g_L. ToothMaker의 설측 편향 Lbi ↑ → g_L ↑ [assumed]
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

-- ── ToothMaker 설측 편향과의 연결 (체인) ──
structure LbiP     where val : Int deriving Repr, Inhabited
structure LingGrow where val : Int deriving Repr, Inhabited
structure ProtoSize where val : Int deriving Repr, Inhabited
instance : LE LbiP      := ⟨fun a b => a.val ≤ b.val⟩
instance : LE LingGrow  := ⟨fun a b => a.val ≤ b.val⟩
instance : LE ProtoSize := ⟨fun a b => a.val ≤ b.val⟩

opaque gOfLbi : LbiP → LingGrow
axiom gOfLbi_ax : Behaves .pos (fun _ => True) gOfLbi
def lingGrowOfLbi : Mech LbiP LingGrow :=
  { name := "Lbi→LingGrow", source := "lingual activator bias expands lingual side (Renvoisé 2017; assumed)",
    cond := fun _ => True, f := gOfLbi, sign := .pos, behaves := gOfLbi_ax }

def protoOfLingGrow : Mech LingGrow ProtoSize where
  name := "LingGrow→Protocone"; source := "protocone = 9·g_L (proved)"
  cond := fun _ => True
  f := fun g => ⟨9 * g.val⟩
  sign := .pos
  behaves := by intro x y _ _ h; have h' : x.val ≤ y.val := h; show 9 * x.val ≤ 9 * y.val; omega

def lbiChain := lingGrowOfLbi ≫ protoOfLingGrow
theorem lbi_enlarges_protocone : lbiChain.sign = .pos := rfl

end FG
