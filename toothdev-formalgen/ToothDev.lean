/-
  ToothDev — 치아 형태발생 메커니즘 라이브러리 (정규화 정수 단위)

  억제 캐스케이드 (Kavanagh, Evans & Jernvall 2007):
    대구치 크기는 활성–억제 균형 d로 정해지고 M3/M1 = 2·(M2/M1) − 1 을 따른다.
    M1 = 100으로 정규화하면  M2 = 100 + d,  M3 = 100 + 2d.
    (d < 0: 뒤로 갈수록 작아짐 — 사람의 전형적 패턴, d = 0: 세 대구치 동일)
  결손 문턱 모델 (Brook 1984): 치배 크기가 문턱 τ = 40 아래면 결손.
  교두 수 (패터닝 캐스케이드의 단순화): 법랑결절 간격이 일정할 때 교두 수 ≈ 크기 / 25.
    M1 = 100 → 4교두. 크기가 100 미만이면 3교두 이하(차상교두 감소에 대응).
  [proved] 정의된 함수에 대해 Lean이 직접 증명  /  [assumed] 문헌의 정성적 주장(axiom)
-/
import MechCore
namespace FG

structure Wnt10a     where val : Int deriving Repr, Inhabited   -- WNT10A 기능
structure Pax9       where val : Int deriving Repr, Inhabited   -- PAX9 기능
structure Eda        where val : Int deriving Repr, Inhabited   -- EDA 신호
structure Sostdc1    where val : Int deriving Repr, Inhabited   -- 엑토딘(SOSTDC1) 발현
structure Activator  where val : Int deriving Repr, Inhabited   -- 중간엽 활성 신호
structure Inhibitor  where val : Int deriving Repr, Inhabited   -- 선행 치배 유래 억제 신호
structure Balance    where val : Int deriving Repr, Inhabited   -- 활성–억제 균형 d
structure M2Size     where val : Int deriving Repr, Inhabited
structure M3Size     where val : Int deriving Repr, Inhabited
structure M2Cusps    where val : Int deriving Repr, Inhabited
structure M3Cusps    where val : Int deriving Repr, Inhabited
structure M2Deficit  where val : Int deriving Repr, Inhabited   -- τ − 크기 (> 0 이면 결손)
structure M3Deficit  where val : Int deriving Repr, Inhabited

instance : LE Wnt10a    := ⟨fun a b => a.val ≤ b.val⟩
instance : LE Pax9      := ⟨fun a b => a.val ≤ b.val⟩
instance : LE Eda       := ⟨fun a b => a.val ≤ b.val⟩
instance : LE Sostdc1   := ⟨fun a b => a.val ≤ b.val⟩
instance : LE Activator := ⟨fun a b => a.val ≤ b.val⟩
instance : LE Inhibitor := ⟨fun a b => a.val ≤ b.val⟩
instance : LE Balance   := ⟨fun a b => a.val ≤ b.val⟩
instance : LE M2Size    := ⟨fun a b => a.val ≤ b.val⟩
instance : LE M3Size    := ⟨fun a b => a.val ≤ b.val⟩
instance : LE M2Cusps   := ⟨fun a b => a.val ≤ b.val⟩
instance : LE M3Cusps   := ⟨fun a b => a.val ≤ b.val⟩
instance : LE M2Deficit := ⟨fun a b => a.val ≤ b.val⟩
instance : LE M3Deficit := ⟨fun a b => a.val ≤ b.val⟩

/-- 결손 문턱 τ -/
def τ : Int := 40

-- ── [proved] 억제 캐스케이드 · 문턱 · 교두 ───────────────────────────
def balanceOfActivator : Mech Activator Balance where
  name := "Activator→Balance"; source := "d = a − i₀, i₀ = 50 고정 (proved)"
  cond := fun _ => True
  f := fun a => ⟨a.val - 50⟩
  sign := .pos
  behaves := by intro x y _ _ h; have h' : x.val ≤ y.val := h; show x.val - 50 ≤ y.val - 50; omega

def balanceOfInhibitor : Mech Inhibitor Balance where
  name := "Inhibitor→Balance"; source := "d = a₀ − i, a₀ = 50 고정 (proved)"
  cond := fun _ => True
  f := fun i => ⟨50 - i.val⟩
  sign := .neg
  behaves := by intro x y _ _ h; have h' : x.val ≤ y.val := h; show 50 - y.val ≤ 50 - x.val; omega

def m2OfBalance : Mech Balance M2Size where
  name := "Balance→M2Size"; source := "IC: M2 = 100 + d (Kavanagh 2007; proved)"
  cond := fun _ => True
  f := fun d => ⟨100 + d.val⟩
  sign := .pos
  behaves := by intro x y _ _ h; have h' : x.val ≤ y.val := h; show 100 + x.val ≤ 100 + y.val; omega

def m3OfBalance : Mech Balance M3Size where
  name := "Balance→M3Size"; source := "IC: M3 = 100 + 2d (Kavanagh 2007; proved)"
  cond := fun _ => True
  f := fun d => ⟨100 + 2 * d.val⟩
  sign := .pos
  behaves := by intro x y _ _ h; have h' : x.val ≤ y.val := h; show 100 + 2 * x.val ≤ 100 + 2 * y.val; omega

def m2Cusps : Mech M2Size M2Cusps where
  name := "M2Size→M2Cusps"; source := "cusps ≈ size / 25, fixed knot spacing (proved)"
  cond := fun _ => True
  f := fun s => ⟨s.val / 25⟩
  sign := .pos
  behaves := by intro x y _ _ h; have h' : x.val ≤ y.val := h; show x.val / 25 ≤ y.val / 25; omega

def m3Cusps : Mech M3Size M3Cusps where
  name := "M3Size→M3Cusps"; source := "cusps ≈ size / 25, fixed knot spacing (proved)"
  cond := fun _ => True
  f := fun s => ⟨s.val / 25⟩
  sign := .pos
  behaves := by intro x y _ _ h; have h' : x.val ≤ y.val := h; show x.val / 25 ≤ y.val / 25; omega

def m2Deficit : Mech M2Size M2Deficit where
  name := "M2Size→M2Deficit"; source := "Brook threshold τ − size (proved)"
  cond := fun _ => True
  f := fun s => ⟨τ - s.val⟩
  sign := .neg
  behaves := by intro x y _ _ h; have h' : x.val ≤ y.val := h; show τ - y.val ≤ τ - x.val; unfold τ; omega

def m3Deficit : Mech M3Size M3Deficit where
  name := "M3Size→M3Deficit"; source := "Brook threshold τ − size (proved)"
  cond := fun _ => True
  f := fun s => ⟨τ - s.val⟩
  sign := .neg
  behaves := by intro x y _ _ h; have h' : x.val ≤ y.val := h; show τ - y.val ≤ τ - x.val; unfold τ; omega

-- ── [assumed] 유전자 → 신호 ─────────────────────────────────────────
opaque actOfWnt : Wnt10a → Activator
axiom actOfWnt_ax : Behaves .pos (fun _ => True) actOfWnt
def activatorOfWnt10a : Mech Wnt10a Activator :=
  { name := "WNT10A→Activator", source := "Wnt signalling drives odontogenic activation (assumed)",
    cond := fun _ => True, f := actOfWnt, sign := .pos, behaves := actOfWnt_ax }

opaque actOfPax9 : Pax9 → Activator
axiom actOfPax9_ax : Behaves .pos (fun _ => True) actOfPax9
def activatorOfPax9 : Mech Pax9 Activator :=
  { name := "PAX9→Activator", source := "PAX9 sustains mesenchymal Bmp4/Msx1 (assumed)",
    cond := fun _ => True, f := actOfPax9, sign := .pos, behaves := actOfPax9_ax }

opaque actOfEda : Eda → Activator
axiom actOfEda_ax : Behaves .pos (fun _ => True) actOfEda
def activatorOfEda : Mech Eda Activator :=
  { name := "EDA→Activator", source := "EDA/EDAR/NF-κB promotes placode growth (assumed)",
    cond := fun _ => True, f := actOfEda, sign := .pos, behaves := actOfEda_ax }

opaque inhOfSost : Sostdc1 → Inhibitor
axiom inhOfSost_ax : Behaves .pos (fun _ => True) inhOfSost
def inhibitorOfSostdc1 : Mech Sostdc1 Inhibitor :=
  { name := "SOSTDC1→Inhibitor", source := "ectodin antagonises Bmp/Wnt (Kassai 2005; assumed)",
    cond := fun _ => True, f := inhOfSost, sign := .pos, behaves := inhOfSost_ax }

end FG
