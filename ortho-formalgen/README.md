# ortho-formalgen

교정적 치아이동 메커니즘을 Lean 4로 형식화하고 조합하는 프로토타입입니다.
MIT Buehler 연구실의 FormalGen(Marom & Buehler, arXiv 2026-11-30) 방식을 작은 규모로 따라 했습니다.

## 구조

| 파일 | 내용 |
|---|---|
| `OrthoCore.lean` | 메커니즘(`Mech`) 정의와 합성 정리 `behaves_comp`. 부호는 곱해지고 성립 조건은 결합됨 |
| `OrthoMech.lean` | 메커니즘 15개 (proved 5, assumed 10) |
| `gen_chains.py` | 타입이 맞는 2–5단계 체인을 모두 열거해 `Chains.lean`을 생성하고 경쟁 경로를 탐지 |
| `Chains.lean` | 생성된 체인 35개, 체인마다 정리 2개 (부호, 거동) |
| `Discovery.lean` | 경쟁 경로에서 도출한 "최적 교정력 구간" 정리 |
| `chains_report.json` | 체인 목록, 경쟁 경로 쌍 |

## 메커니즘 라이브러리

- **proved**: 힘→PDL 응력, 응력→관류(−), 관류→초자양변성(−), 힘→긴장측 변형률, 골흡수→이동 속도
- **assumed (문헌 가정)**: 응력→RANKL/OPG(σ ≤ 20일 때), RANKL→파골세포, 파골세포→골흡수, 초자양변성→속도(−, lag phase), 응력→치근흡수, 초자양변성→치근흡수, 긴장→조골세포(ε ≤ 40일 때), 조골세포→골침착, M/F→치경부 응력(−, M/F ≤ 10일 때)
- **확장(addition mutation)**: 피질골 천공(MOP)→RANKL (RAP)

수치는 단위를 정규화한 예시값입니다(치근 면적 200, 기준 관류 30, 임계 관류 10).

## 결과

- 기본 14개 메커니즘에서 체인 32개, MOP 메커니즘을 추가하면 35개가 나오고, 모두 추가 증명 탐색 없이 합성만으로 인증됩니다.
- 같은 입력·출력 사이에 부호가 반대인 경로 쌍 3개가 탐지됩니다(힘→속도, M/F→속도, 응력→속도).
- `Discovery.lean`에서 증명한 내용:
  - F ≤ 40이면 초자양변성은 0이고, 흡수 경로의 성립 조건 안에 있으므로 힘이 클수록 속도가 단조 증가
  - F ≥ 42이면 초자양변성이 반드시 생기고, 흡수 경로의 조건을 벗어남

## 실행

```bash
# Lean 4 (v4.15.0, Mathlib 불필요)
lean -o OrthoCore.olean OrthoCore.lean
LEAN_PATH=. lean -o OrthoMech.olean OrthoMech.lean
python3 gen_chains.py
LEAN_PATH=. lean Chains.lean
LEAN_PATH=. lean Discovery.lean
```
`./run.sh` 하나로도 전체를 돌릴 수 있습니다.

## 한계

- Lean은 명시한 가정 아래에서 수학적 결론이 맞는지 검증합니다. `axiom`으로 둔 생물학 메커니즘 자체가 실제로 참인지는 검증하지 않습니다.
- 정성적 단조성만 다룹니다. 경로 간 크기 비교(어느 경로가 우세한지)는 정량 모델이나 FEA가 필요합니다.
- 합성된 조건이 실제로 충족 가능한지(공집합 여부)는 자동으로 검사하지 않습니다.
- 다음 단계 후보: 범주 법칙(항등·결합) 증명, 실수 기반 정량 모델(Mathlib), FEA 연동, 메커니즘 추출 에이전트.
