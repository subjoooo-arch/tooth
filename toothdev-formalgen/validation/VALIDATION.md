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

## 출처

`mouse_2014.txt`는 [jernvall-lab/ToothMaker](https://github.com/jernvall-lab/ToothMaker)의 `examples/mouse_2014.txt`를 그대로 가져왔습니다. ToothMaker는 MIT 라이선스이며 원문은 `LICENSE-ToothMaker`에 있습니다.
