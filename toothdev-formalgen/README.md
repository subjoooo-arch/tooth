# toothdev-formalgen

치아 형태발생 이론을 Lean 4로 형식화하고 조합하는 프로토타입입니다. `ortho-formalgen`과 같은 프레임워크(`MechCore.lean`)를 씁니다.

| 파일 | 엮은 이론 |
|---|---|
| `ToothDev.lean`, `Theorems.lean` | 억제 캐스케이드 × Brook 결손 문턱 × 유전자 |
| `ToothMakerAbs.lean` | ToothMaker(억제 범위 안에 새 결절 없음)의 상악 대구치 추상 모델 × 억제 캐스케이드 |
| `Integration.lean` | 패터닝 캐스케이드(개시 순서) × power cascade(거듭제곱 성장) × ToothMaker 설측 편향 |

## 엮은 이론

- **억제 캐스케이드** (Kavanagh, Evans & Jernvall 2007): 대구치 크기는 활성–억제 균형 d로 정해지고 `M3/M1 = 2·(M2/M1) − 1`을 따릅니다. M1 = 100으로 정규화하면 `M2 = 100 + d`, `M3 = 100 + 2d`입니다.
- **결손 문턱 모델** (Brook 1984): 치배 크기가 문턱 τ = 40 아래면 결손됩니다.
- **패터닝 캐스케이드의 단순화**: 법랑결절 간격이 일정하면 교두 수 ≈ 크기 / 25 (M1 = 4교두).
- **유전자 → 신호 (문헌 가정)**: WNT10A, PAX9, EDA는 활성 신호를 높이고, SOSTDC1(엑토딘)은 억제 신호를 높입니다.

수치는 정규화한 예시값입니다.

## 증명한 정리 (`Theorems.lean`)

| 정리 | 내용 |
|---|---|
| `ic_middle_rule` | M2는 M1과 M3의 평균 |
| `m3_lost_first` | M2가 결손이면 M3도 반드시 결손 |
| `no_m2_only` | M2만 없고 M3는 있는 경우는 생기지 않음 |
| `regime_all_present` | d ≥ −30이면 대구치 모두 존재 |
| `regime_m3_only` | −60 ≤ d < −30이면 M3만 결손 |
| `regime_m2_m3` | d < −60이면 M2와 M3 모두 결손 |
| `cusp_gradient` | d ≤ 0이면 교두 수 M1(4) ≥ M2 ≥ M3 |
| `hypocone_reduction` | −25 ≤ d < 0이면 M2는 정확히 3교두, M3는 3교두 이하 |
| `wnt_protects` 등 | WNT10A·PAX9·EDA 기능 ↑ → M3 결손 지표 ↓, 엑토딘 ↑ → M3 결손 지표 ↑ |
| `wnt_loss_raises_m3_deficit` | WNT10A 기능이 낮을수록 M3 결손 지표가 커짐 |
| `wnt_variant_m3_first` | 어떤 WNT10A 변이든 M2를 결손시키면 M3도 결손시킴 |

## ToothMaker 추상 모델 (`ToothMakerAbs.lean`)

ToothMaker에서 법랑결절은 활성인자가 문턱을 넘는 곳에 생기고, 기존 결절의 억제 범위 r 안에는 새 결절이 생기지 않습니다. 이를 교두 열 단위로 단순화했습니다.

- 한 열의 교두 수 = [r ≤ 길이] + [2r ≤ 길이] (열당 최대 2개)
- 협측 열(paracone, metacone) 길이 L, 설측 열(protocone, hypocone) 길이 L − 10
- 파라미터 효과 (가정): Act ↑ → r ↓, Inh ↑ → r ↑, Di ↑ → r ↓, Egr ↑ → L ↑. Di는 처음에 반대로 두었다가 ToothMaker 시뮬레이션 검증에서 반박되어 수정했습니다 ([`validation/`](validation/VALIDATION.md)).
- 기준값 L = 60, r = 25에서 4교두 (상악 제1대구치)

| 정리 | 내용 |
|---|---|
| `act_more_cusps`, `inh_fewer_cusps`, `di_more_cusps`, `egr_more_cusps`, `wnt_more_cusps` | 파라미터·유전자 → 교두 수의 방향 (합성으로 인증) |
| `lingual_reduces_first` | 협측 열이 줄었다면 설측 열은 이미 줄어 있음 |
| `hypocone_loss_by_size` | 50 ≤ L < 60이면 정확히 3교두 (hypocone 소실) |
| `hypocone_loss_by_inhibition` | 25 < r ≤ 30이면 정확히 3교두 |
| `ic_M2_hypocone` | 억제 캐스케이드 균형 −10 ≤ d < 0인 M2는 3교두 |
| `first_loss_is_lingual` | 3교두가 되는 모든 경우에 남는 것은 협측 2 + 설측 1 |

크기를 줄이는 경로(억제 캐스케이드, Egr)와 억제를 키우는 경로(Inh, Di) 모두 hypocone을 가장 먼저 없앱니다.

## 이론 통합 (`Integration.lean`)

- 패터닝 캐스케이드의 개시 순서: paracone → protocone → metacone → hypocone
- power cascade: 개시 후 최종 크기 = g · (T − t)^β (β = 2, T = 4 예시값)
- 협측 성장률 g_B, 설측 성장률 g_L (생물학적 실체는 미정. ToothMaker의 Lbi로 가정했다가 검증에서 반박되어 제거)
- 사람 상악 제1대구치에서 관찰되는 크기 순서: protocone > paracone > metacone > hypocone

| 정리 | 내용 |
|---|---|
| `no_bias_fails` | 설측 편향이 없으면(g_L = g_B) 개시 순서와 power cascade만으로는 관찰 순서가 나오지 않음 |
| `human_order_iff` | 관찰 순서가 나올 필요충분조건: 16·g_B < 9·g_L 이고 g_L < 4·g_B |
| `human_order_witness` | 조건을 만족하는 값이 존재함 (g_B = 9, g_L = 20) |
| `too_much_bias` | 설측 편향이 4배 이상이면 hypocone이 metacone보다 커짐 |
| `shorter_growth_drops_hypocone` | 성장 기간이 줄면 가장 늦게 개시하는 hypocone이 먼저 사라짐 |
| `timing_only_fails` | 어떤 시간 가중치든 편향이 없으면 늦게 생긴 protocone이 paracone보다 작음 |
| `calibrated_example` 등 | 시뮬레이션 보정 가중치에서 설측 5% 우위면 사람 순서 성립, 1%는 부족, 10%는 과다 |
| `proto_first_no_bias_needed` | protocone이 먼저 생기는 순서라면 편향 없이도 관찰 순서가 나옴 (사람은 paracone이 먼저라 해당 안 됨) |

세 이론을 엮으면 사람 상악 대구치의 교두 크기 순서에 필요한 설측 성장 우위의 범위가 나옵니다. 예시값(같은 간격, β = 2)에서는 1.78–4배이고, ToothMaker에서 보정한 값(실제 개시 시점, β ≈ 0.18)에서는 1.5–9.7%입니다. 이 범위는 β와 T 값에 따라 달라집니다(일반식: (T/(T−1))^β < g_L/g_B < ((T−2)/(T−3))^β). ToothMaker 검증에서 이 요인은 Lbi가 아닌 것으로 나왔습니다.

## 임상·진화적 해석

- 사람에서 제3대구치 결손이 가장 흔하고, 제2대구치만 단독으로 결손되는 경우가 드물다는 관찰과 같은 방향입니다. 억제 캐스케이드와 문턱 모델을 합성하면 결손 순서(M3 → M2)가 정리로 나옵니다.
- 같은 균형 d가 크기와 교두 수를 함께 정하므로, 결손(hypodontia)과 왜소치·교두 감소(microdontia, 차상교두 감소)가 함께 나타나는 경향이 설명됩니다.
- 유전자 체인은 결손 유전자(WNT10A, PAX9, EDA)가 어떤 경로로 M3 결손 위험을 높이는지 형식적으로 연결합니다.

## 시뮬레이션 검증 (`validation/`)

공개된 ToothMaker C++ 모델로 마우스 기준값 주변 파라미터 스윕(약 170회)을 돌려 axiom을 확인했습니다. 자세한 내용은 [`validation/VALIDATION.md`](validation/VALIDATION.md)에 있습니다.

- Inh(τ = −0.82), Bbi(+1.00)는 강하게 지지, Act·Egr·Lbi는 약하게 지지 (관계가 들쭉날쭉함)
- Di는 반박되어(τ = +0.72) Lean 가정을 수정
- 결절이 하나 줄어든 47개 실행 중 46개에서 가장 늦게 개시한 결절이 사라짐 → "늦게 생긴 교두가 먼저 사라진다"를 강하게 지지
- 사람 상악 대구치형 기준값(개시 순서와 크기 순서가 모두 사람과 같은 치관, `validation/human_like_281.txt`)을 찾아 검증: 교두가 3개로 준 71개 실행 중 70개에서 hypocone 소실
- Lean 통합 모델의 Lbi → 설측 성장 가정은 지지되지 않아(τ = −0.23) 라이브러리에서 제거. 인과 실험에서도 단일 파라미터로 특정되지 않음
- 시뮬레이션의 실제 개시 시점과 유효 지수 β ≈ 0.18로 보정하면, 사람 크기 순서에 필요한 설측 성장 우위는 1.5–9.7% (시뮬레이션 사람형 치관의 3–9%와 일치)

## 실행

```bash
./run.sh   # Lean 4 v4.15.0, Mathlib 불필요
```

## 한계와 다음 단계

- 크기–교두 관계와 ToothMaker 추상 모델은 매우 단순한 근사입니다. ToothMaker의 실제 파라미터–교두 관계는 구간마다 울퉁불퉁하므로, 여기서 가정한 단조성은 생존 가능한 파라미터 범위 안의 국소적 주장입니다.
- 사람형 기준값은 마우스 기준값 근처에서 찾은 것이고 사람 치아 크기·발생 시간에 보정되지 않았습니다.
- 다음 단계 후보: 사람 대구치 교두 면적 실측 비율(protocone/paracone)과 보정된 범위 비교, 사람 치배 발생 시간 자료로 개시 시점 보정.
- 균형 d 하나가 세 대구치를 모두 정하는 모델입니다. 실제로는 치배마다 국소 요인이 더해집니다.
- 전치부와 소구치(치아 유형별 캐스케이드), 상악 대구치 교두 변이 데이터와의 비교는 아직 들어 있지 않습니다.
