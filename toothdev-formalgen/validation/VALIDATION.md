# ToothMaker 시뮬레이션 검증

`ToothMakerAbs.lean`과 `Integration.lean`에서 axiom으로 둔 파라미터 효과 방향을 공개된 ToothMaker 모델(jernvall-lab/ToothMaker, `models/tribosphenic` C++ 버전 `humppa_cpp`)로 확인했습니다. FormalGen에서 Lean 검사 뒤 유한요소 시험을 하는 단계에 해당합니다.

## 방법

- 기준값: `mouse_2014.txt` (Harjunmaa 2014 마우스 하악 제1대구치, 14000 iteration)
- 파라미터마다 야생형의 0.5–1.5배를 0.05 간격으로 21개 값 (Act, Inh, Di, Da, Egr, Lbi, Bbi). Lbi와 Bbi는 1.1배 이상에서 유효한 치아가 나오지 않음
- 법랑결절 수: `.dad` 출력에서 결절 세포의 연결 성분 수 (`dad_knots.py`)
- 개시 순서: 야생형을 500 iteration 간격으로 끊어 돌려 각 결절이 처음 나타나는 시점 기록
- 입력 파일의 Abi/Pbi, Lbi/Bbi 이름을 맞바꿔 GUI와 같은 조건으로 실행 (humppa_cpp 이름 기반 읽기의 알려진 문제 B1)
- 야생형은 결절 5개로, 문헌의 야생형 마우스 5개와 일치

## 결과

![sweeps](sweep_knots.png)

| 파라미터 | Lean 모델의 가정 | 시뮬레이션 (Kendall τ, 배율 vs 결절 수) | 판정 |
|---|---|---|---|
| Inh | ↑ → 교두 ↓ | −0.82 | 지지 |
| Act | ↑ → 교두 ↑ | +0.35 (들쭉날쭉) | 약하게 지지 |
| Egr | ↑ → 교두 ↑ | +0.44 (들쭉날쭉) | 약하게 지지 |
| Bbi | ↑ → 교두 ↑ | +1.00 (유효 범위 0.5–1.1) | 지지 |
| Lbi | ↑ → 교두 ↑ | +0.22 (유효 범위 0.5–1.05) | 약하게 지지 |
| Di | ↑ → 교두 ↓ | **+0.72** | **반박** → 가정을 Di ↑ → 교두 ↑로 수정 |
| Da | (모델에 없음) | +0.46 | – |

**개시 순서와 소실 순서**: 야생형 결절은 중앙 2개(약 3000 iter 이전) → 원심 2개(12500, 13000) → 근심 설측 1개(13500) 순으로 나타났습니다. 스윕 중 결절이 4개로 줄어든 47개 실행에서 사라진 결절은 46개가 가장 늦게 개시한 결절이었습니다. "가장 늦게 개시한 교두가 가장 먼저 사라진다"(`shorter_growth_drops_hypocone`, `hypocone_implies_others`의 원리)를 강하게 지지합니다. 마우스 하악 대구치에서 가장 늦게 생기는 교두는 근심 설측(anteroconid 부근)이고, 사람 상악 대구치에서는 hypocone에 해당합니다.

## 해석과 한계

- 파라미터–결절 수 관계는 전반적으로 들쭉날쭉합니다(Couzens 2021의 "rugged landscape"와 일치). Lean 모델의 단조성 가정은 경향으로만 성립하고, 작은 구간 안에서는 자주 어긋납니다.
- Di 결과는 직관(억제인자가 멀리 퍼지면 억제 범위가 넓어진다)과 반대입니다. 확산이 빠르면 억제인자가 희석되어 국소 억제가 약해지는 효과가 더 크게 작용하는 것으로 보입니다. 이 해석 자체는 아직 확인하지 않았습니다.
- 검증은 마우스 하악 대구치 한 가지 기준값에서만 했습니다. 사람 상악 대구치에 해당하는 기준값은 아직 없습니다.

## 재현

```bash
git clone https://github.com/jernvall-lab/ToothMaker && cd ToothMaker/models/tribosphenic && make cpp
HUMPPA=$PWD/bin/humppa_cpp_64bit python3 /path/to/validation/sweep.py   # 2코어 약 3분
```

# 2부: 사람 상악 대구치형 기준값

## 방법

1. **후보 탐색** (`search.py`): 마우스 기준값의 13개 파라미터를 무작위로 바꿔 400회 실행하고, 교두 4개가 근심·원심 × 협측·설측 사분면에 하나씩 놓인 치관 68개를 골랐습니다. 방향은 +x 원심, +y 설측입니다(Bbi를 올리면 −y 쪽만 넓어지는 것으로 확인).
2. **교두 크기** (`dad_knots.territories`): 각 세포를 가장 가까운 법랑결절에 배정한 세포 수(교두 기저 면적에 해당). z 높이는 먼저 생긴 근심 교두들이 모두 최상단층(z = 1)에 붙어 있어 크기 비교에 쓸 수 없었습니다.
3. **개시 순서** (`initiation_scan.py`): 68개 치관을 1000 iteration 간격으로 다시 돌려 교두가 처음 나타나는 시점을 기록했습니다.
4. **사람형 기준값 검증** (`validate_human.py`): 8개 파라미터를 0.8–1.2배(21값)로 바꿔 교두가 3개로 줄 때 어느 교두가 사라지는지 기록했습니다.

## 결과

| 질문 | 결과 |
|---|---|
| 사람 크기 순서(protocone > paracone > metacone > hypocone)가 나오는가 | 68개 중 16개 |
| 그중 사람 개시 순서(paracone 먼저)까지 같은 치관 | 1개 (seed 281, `human_like_281.txt`) |
| 근심 두 교두 중 먼저 생긴 쪽이 더 큰가 | 24개 중 14개 (약한 지지) |
| Lbi/Bbi ↑ → 설측/협측 면적비 ↑ (Lean 통합 모델의 Lbi → g_L 가정) | τ = −0.23, **지지되지 않음** → Lean에서 연결 제거 |
| paracone이 먼저인 11개에서 protocone/paracone 면적비와 연관된 파라미터 | Egr +0.38, Da +0.35, Abi −0.31 (표본이 작음) |

**사람형 기준값 seed 281**: 개시 paracone(2750) → protocone(3500) → metacone(13250) → hypocone(13750), 면적 protocone 109 > paracone 106 > metacone 61 > hypocone 53.

![human baseline](human_baseline_sweeps.png)

- 파라미터를 바꿔 교두가 3개로 준 **71개 실행 중 70개에서 사라진 교두는 hypocone**이었습니다. 가장 늦게 생기고 가장 작은 교두가 가장 먼저 사라진다는 Lean 정리(`shorter_growth_drops_hypocone`, `first_loss_is_lingual`)를 강하게 지지합니다.
- 이 기준값은 여러 파라미터를 2–8%만 바꿔도 hypocone이 사라질 만큼 4→3 경계 가까이에 있습니다. 사람 대구치에서 hypocone의 변이가 가장 크다는 관찰(Dinh & Harris 2005)과 같은 방향입니다.
- Inh ↑ → hypocone 소실(`hypocone_loss_by_inhibition`과 일치), Egr ↓ → 교두 감소, Di ↓ → 교두 감소(1부의 Di 수정과 일치)도 확인됐습니다.
- Lbi ↑ 역시 hypocone을 없앴습니다. 설측 편향이 설측 교두를 키운다는 직관과 반대입니다.

## 해석

- 사람 상악 대구치는 paracone이 먼저 생기는데도 protocone이 더 큽니다. 개시 순서와 거듭제곱 성장만으로는 이 순서가 나오지 않는다는 Lean 정리(`no_bias_fails`)는 그대로 유효합니다. 시뮬레이션은 빠진 요인이 ToothMaker의 Lbi가 아니라는 점을 보여 줍니다. 후보는 Egr, Da 같은 성장·확산 파라미터지만 아직 근거가 약합니다.
- protocone이 먼저 생기는 경로라면 편향 없이도 사람 크기 순서가 나옵니다(`proto_first_no_bias_needed`). seed 111 기준값이 이 경로였습니다. 같은 최종 형태에 서로 다른 발생 경로로 도달할 수 있다는 뜻입니다.

## 한계

- 사람형 기준값은 마우스 기준값 근처에서 찾은 것입니다. 사람 치아 크기·세포 수·발생 시간에 맞춘 보정은 아닙니다.
- 면적 지표는 세포 수 기반의 근사이고, 개시 시점은 250–1000 iteration 간격으로만 구했습니다.
- seed 281 하나에 의존하는 결과가 많습니다. 사람형 후보를 더 찾으려면 탐색 범위를 넓혀야 합니다.

# 3부: 탐색 확장, 인과 실험, 시간 보정

## 탐색 확장 (`search2.py`)

파라미터 범위를 넓혀(대부분 0.6–1.6배) 1000회를 더 돌렸습니다. 4교두 사분면 치관 56개, 그중 protocone > paracone 21개의 개시 순서를 구했습니다. 1부와 합쳐 **사람형 경로(paracone이 먼저 생기는데 protocone이 더 큼) 치관은 8개, 그중 크기 순서 전체가 사람과 같은 치관은 4개**(seed 281, 1408, 1630, 1741)입니다.

사람형 경로 치관은 다른 치관보다 Lbi/Bbi가 낮았습니다(중앙값 0.83 대 1.16, 효과 크기 −0.46~−0.59). Egr은 높았습니다(+0.55, protocone이 먼저 생기거나 동시에 생기는 치관과 비교).

## 인과 실험 (`lbi_causal.py`)

크기 순서가 완전히 사람형인 4개 치관에서 Lbi 또는 Bbi만 0.8–1.2배로 바꿨습니다.
- protocone/paracone 면적비가 움직이는 방향은 치관마다 달랐습니다.
- 4교두 배치가 자주 깨졌습니다(3교두나 5교두 이상).
- 설측 편향이 protocone 결절을 가장자리로 밀어낸다는 가설도 검사했으나 지지되지 않았습니다(124개 치관, τ = −0.16, 결절 위치와 면적비 τ = +0.04).

결론적으로 치관 간에 보인 Lbi/Bbi 연관은 국소적인 원인 효과가 아닙니다. ToothMaker 파라미터 하나를 "설측 성장 요인"으로 특정할 수 없었습니다.

## 시간 보정

89개 치관에서 교두별 log(면적)을 log(남은 성장 시간)에 회귀하면 **유효 지수 β의 중앙값은 0.18**(사분위 0.07–0.24)입니다. 여기서 β는 ToothMaker의 세포 수 면적에 대한 유효 지수이고, Evans 2021의 power cascade 지수와는 다른 양입니다. 개시 시점은 근심 두 교두가 초반(약 2000), 원심 두 교두가 후반(약 13000)에 몰려 있습니다.

실제 개시 시점과 β = 0.18을 넣으면, 사람 순서에 필요한 설측 성장 우위는 **1.015 < g_L/g_B < 1.097**입니다. 시뮬레이션 사람형 치관의 protocone 우위(3–9%)와 같은 범위입니다. 처음 Lean 예시가 요구한 1.78–4배는 교두가 같은 간격으로 생긴다는 가정과 β = 2에서 나온 값이었습니다.

Lean 반영 (`Integration.lean`):
- `timing_only_fails`: 늦게 생긴 교두일수록 작아지는 어떤 시간 가중치든, 편향이 없으면 protocone은 paracone보다 작음 (β, 간격과 무관)
- `calibrated_example`: 보정 가중치에서 설측 5% 우위면 사람 순서 성립
- `calibrated_too_small`, `calibrated_too_large`: 1% 우위는 부족, 10% 우위는 hypocone이 metacone을 넘음

## 해석

사람 상악 대구치의 크기 순서는 개시 순서만으로는 나오지 않지만, 설측에 몇 퍼센트 정도의 작은 성장 우위만 있으면 나옵니다. 이 우위가 ToothMaker의 어떤 단일 파라미터에 해당하는지는 아직 특정되지 않았고, 시뮬레이션에서는 여러 파라미터 조합이 만드는 결과로 보입니다.

## 출처

`mouse_2014.txt`는 [jernvall-lab/ToothMaker](https://github.com/jernvall-lab/ToothMaker)의 `examples/mouse_2014.txt`를 그대로 가져왔습니다. ToothMaker는 MIT 라이선스이며 원문은 `LICENSE-ToothMaker`에 있습니다.
`human_like_281.txt`는 이 파라미터 파일을 바탕으로 무작위 탐색으로 만든 파생 파라미터입니다.
