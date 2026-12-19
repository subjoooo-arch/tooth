/-
  MechCore — FormalGen 방식의 최소 프레임워크 (ortho-formalgen에서 복사) (Lean 4 core only, Mathlib 없음)

  * 물리량(objects)   : 순서(≤)가 있는 타입
  * 메커니즘(morphisms): 성립 조건(cond) 위에서 단조증가(pos) 또는 단조감소(neg)인 함수
  * 합성               : 부호는 곱해지고, 조건은 "앞 조건 ∧ 뒤 조건(중간값)"으로 결합됨
  핵심 정리 `behaves_comp` 하나로 모든 체인이 추가 증명 탐색 없이 인증된다.
-/
namespace FG

inductive Sgn where
  | pos | neg
  deriving DecidableEq, Repr

def Sgn.mul : Sgn → Sgn → Sgn
  | .pos, s    => s
  | .neg, .pos => .neg
  | .neg, .neg => .pos

/-- 조건 c를 만족하는 두 점 사이에서 f가 sign 방향으로 단조임 -/
def Behaves {α β : Type} [LE α] [LE β] : Sgn → (α → Prop) → (α → β) → Prop
  | .pos, c, f => ∀ x y, c x → c y → x ≤ y → f x ≤ f y
  | .neg, c, f => ∀ x y, c x → c y → x ≤ y → f y ≤ f x

/-- 메커니즘 = 입력 타입, 출력 타입, 성립 조건, 거동 주장과 그 증명(또는 문헌 가정) -/
structure Mech (α β : Type) [LE α] [LE β] where
  name    : String
  source  : String
  cond    : α → Prop
  f       : α → β
  sign    : Sgn
  behaves : Behaves sign cond f

/-- 합성 정리: 두 메커니즘의 거동 주장으로부터 체인의 거동이 따라 나온다 -/
theorem behaves_comp {α β γ : Type} [LE α] [LE β] [LE γ]
    {s₁ s₂ : Sgn} {c₁ : α → Prop} {c₂ : β → Prop} {f : α → β} {g : β → γ}
    (h₁ : Behaves s₁ c₁ f) (h₂ : Behaves s₂ c₂ g) :
    Behaves (s₁.mul s₂) (fun x => c₁ x ∧ c₂ (f x)) (g ∘ f) := by
  cases s₁ <;> cases s₂ <;> intro x y hx hy hxy
  · exact h₂ _ _ hx.2 hy.2 (h₁ x y hx.1 hy.1 hxy)
  · exact h₂ _ _ hx.2 hy.2 (h₁ x y hx.1 hy.1 hxy)
  · exact h₂ _ _ hy.2 hx.2 (h₁ x y hx.1 hy.1 hxy)
  · exact h₂ _ _ hy.2 hx.2 (h₁ x y hx.1 hy.1 hxy)

def Mech.comp {α β γ : Type} [LE α] [LE β] [LE γ]
    (m₁ : Mech α β) (m₂ : Mech β γ) : Mech α γ where
  name    := m₁.name ++ " ⟶ " ++ m₂.name
  source  := m₁.source ++ "; " ++ m₂.source
  cond    := fun x => m₁.cond x ∧ m₂.cond (m₁.f x)
  f       := m₂.f ∘ m₁.f
  sign    := m₁.sign.mul m₂.sign
  behaves := behaves_comp m₁.behaves m₂.behaves

infixl:80 " ≫ " => Mech.comp

end FG
