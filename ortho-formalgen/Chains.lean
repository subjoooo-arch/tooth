import OrthoMech
namespace Ortho
open Ortho

def chain0 := stressOfForce ≫ perfusionOfStress
theorem chain0_sign : chain0.sign = .neg := rfl
theorem chain0_ok : Behaves .neg chain0.cond chain0.f := chain0.behaves

def chain1 := stressOfForce ≫ perfusionOfStress ≫ hyalinOfPerfusion
theorem chain1_sign : chain1.sign = .pos := rfl
theorem chain1_ok : Behaves .pos chain1.cond chain1.f := chain1.behaves

def chain2 := stressOfForce ≫ perfusionOfStress ≫ hyalinOfPerfusion ≫ velocityOfHyalin
theorem chain2_sign : chain2.sign = .neg := rfl
theorem chain2_ok : Behaves .neg chain2.cond chain2.f := chain2.behaves

def chain3 := stressOfForce ≫ perfusionOfStress ≫ hyalinOfPerfusion ≫ rootResOfHyalin
theorem chain3_sign : chain3.sign = .pos := rfl
theorem chain3_ok : Behaves .pos chain3.cond chain3.f := chain3.behaves

def chain4 := stressOfForce ≫ ranklOfStress
theorem chain4_sign : chain4.sign = .pos := rfl
theorem chain4_ok : Behaves .pos chain4.cond chain4.f := chain4.behaves

def chain5 := stressOfForce ≫ ranklOfStress ≫ osteoclastOfRankl
theorem chain5_sign : chain5.sign = .pos := rfl
theorem chain5_ok : Behaves .pos chain5.cond chain5.f := chain5.behaves

def chain6 := stressOfForce ≫ ranklOfStress ≫ osteoclastOfRankl ≫ resorptionOfOsteoclast
theorem chain6_sign : chain6.sign = .pos := rfl
theorem chain6_ok : Behaves .pos chain6.cond chain6.f := chain6.behaves

def chain7 := stressOfForce ≫ ranklOfStress ≫ osteoclastOfRankl ≫ resorptionOfOsteoclast ≫ velocityOfResorption
theorem chain7_sign : chain7.sign = .pos := rfl
theorem chain7_ok : Behaves .pos chain7.cond chain7.f := chain7.behaves

def chain8 := stressOfForce ≫ rootResOfStress
theorem chain8_sign : chain8.sign = .pos := rfl
theorem chain8_ok : Behaves .pos chain8.cond chain8.f := chain8.behaves

def chain9 := perfusionOfStress ≫ hyalinOfPerfusion
theorem chain9_sign : chain9.sign = .pos := rfl
theorem chain9_ok : Behaves .pos chain9.cond chain9.f := chain9.behaves

def chain10 := perfusionOfStress ≫ hyalinOfPerfusion ≫ velocityOfHyalin
theorem chain10_sign : chain10.sign = .neg := rfl
theorem chain10_ok : Behaves .neg chain10.cond chain10.f := chain10.behaves

def chain11 := perfusionOfStress ≫ hyalinOfPerfusion ≫ rootResOfHyalin
theorem chain11_sign : chain11.sign = .pos := rfl
theorem chain11_ok : Behaves .pos chain11.cond chain11.f := chain11.behaves

def chain12 := hyalinOfPerfusion ≫ velocityOfHyalin
theorem chain12_sign : chain12.sign = .pos := rfl
theorem chain12_ok : Behaves .pos chain12.cond chain12.f := chain12.behaves

def chain13 := hyalinOfPerfusion ≫ rootResOfHyalin
theorem chain13_sign : chain13.sign = .neg := rfl
theorem chain13_ok : Behaves .neg chain13.cond chain13.f := chain13.behaves

def chain14 := tensionOfForce ≫ osteoblastOfTension
theorem chain14_sign : chain14.sign = .pos := rfl
theorem chain14_ok : Behaves .pos chain14.cond chain14.f := chain14.behaves

def chain15 := tensionOfForce ≫ osteoblastOfTension ≫ depositionOfOsteoblast
theorem chain15_sign : chain15.sign = .pos := rfl
theorem chain15_ok : Behaves .pos chain15.cond chain15.f := chain15.behaves

def chain16 := ranklOfStress ≫ osteoclastOfRankl
theorem chain16_sign : chain16.sign = .pos := rfl
theorem chain16_ok : Behaves .pos chain16.cond chain16.f := chain16.behaves

def chain17 := ranklOfStress ≫ osteoclastOfRankl ≫ resorptionOfOsteoclast
theorem chain17_sign : chain17.sign = .pos := rfl
theorem chain17_ok : Behaves .pos chain17.cond chain17.f := chain17.behaves

def chain18 := ranklOfStress ≫ osteoclastOfRankl ≫ resorptionOfOsteoclast ≫ velocityOfResorption
theorem chain18_sign : chain18.sign = .pos := rfl
theorem chain18_ok : Behaves .pos chain18.cond chain18.f := chain18.behaves

def chain19 := osteoclastOfRankl ≫ resorptionOfOsteoclast
theorem chain19_sign : chain19.sign = .pos := rfl
theorem chain19_ok : Behaves .pos chain19.cond chain19.f := chain19.behaves

def chain20 := osteoclastOfRankl ≫ resorptionOfOsteoclast ≫ velocityOfResorption
theorem chain20_sign : chain20.sign = .pos := rfl
theorem chain20_ok : Behaves .pos chain20.cond chain20.f := chain20.behaves

def chain21 := resorptionOfOsteoclast ≫ velocityOfResorption
theorem chain21_sign : chain21.sign = .pos := rfl
theorem chain21_ok : Behaves .pos chain21.cond chain21.f := chain21.behaves

def chain22 := osteoblastOfTension ≫ depositionOfOsteoblast
theorem chain22_sign : chain22.sign = .pos := rfl
theorem chain22_ok : Behaves .pos chain22.cond chain22.f := chain22.behaves

def chain23 := peakStressOfMF ≫ perfusionOfStress
theorem chain23_sign : chain23.sign = .pos := rfl
theorem chain23_ok : Behaves .pos chain23.cond chain23.f := chain23.behaves

def chain24 := peakStressOfMF ≫ perfusionOfStress ≫ hyalinOfPerfusion
theorem chain24_sign : chain24.sign = .neg := rfl
theorem chain24_ok : Behaves .neg chain24.cond chain24.f := chain24.behaves

def chain25 := peakStressOfMF ≫ perfusionOfStress ≫ hyalinOfPerfusion ≫ velocityOfHyalin
theorem chain25_sign : chain25.sign = .pos := rfl
theorem chain25_ok : Behaves .pos chain25.cond chain25.f := chain25.behaves

def chain26 := peakStressOfMF ≫ perfusionOfStress ≫ hyalinOfPerfusion ≫ rootResOfHyalin
theorem chain26_sign : chain26.sign = .neg := rfl
theorem chain26_ok : Behaves .neg chain26.cond chain26.f := chain26.behaves

def chain27 := peakStressOfMF ≫ ranklOfStress
theorem chain27_sign : chain27.sign = .neg := rfl
theorem chain27_ok : Behaves .neg chain27.cond chain27.f := chain27.behaves

def chain28 := peakStressOfMF ≫ ranklOfStress ≫ osteoclastOfRankl
theorem chain28_sign : chain28.sign = .neg := rfl
theorem chain28_ok : Behaves .neg chain28.cond chain28.f := chain28.behaves

def chain29 := peakStressOfMF ≫ ranklOfStress ≫ osteoclastOfRankl ≫ resorptionOfOsteoclast
theorem chain29_sign : chain29.sign = .neg := rfl
theorem chain29_ok : Behaves .neg chain29.cond chain29.f := chain29.behaves

def chain30 := peakStressOfMF ≫ ranklOfStress ≫ osteoclastOfRankl ≫ resorptionOfOsteoclast ≫ velocityOfResorption
theorem chain30_sign : chain30.sign = .neg := rfl
theorem chain30_ok : Behaves .neg chain30.cond chain30.f := chain30.behaves

def chain31 := peakStressOfMF ≫ rootResOfStress
theorem chain31_sign : chain31.sign = .neg := rfl
theorem chain31_ok : Behaves .neg chain31.cond chain31.f := chain31.behaves

def chain32 := ranklOfPerforation ≫ osteoclastOfRankl
theorem chain32_sign : chain32.sign = .pos := rfl
theorem chain32_ok : Behaves .pos chain32.cond chain32.f := chain32.behaves

def chain33 := ranklOfPerforation ≫ osteoclastOfRankl ≫ resorptionOfOsteoclast
theorem chain33_sign : chain33.sign = .pos := rfl
theorem chain33_ok : Behaves .pos chain33.cond chain33.f := chain33.behaves

def chain34 := ranklOfPerforation ≫ osteoclastOfRankl ≫ resorptionOfOsteoclast ≫ velocityOfResorption
theorem chain34_sign : chain34.sign = .pos := rfl
theorem chain34_ok : Behaves .pos chain34.cond chain34.f := chain34.behaves

end Ortho
