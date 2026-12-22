---
author: Shigeto R. Nishitani
css: .style_w_link_button.css
lang: ja
title: "d5_1020:線形代数LA_sympy (QR vs SVD)"
---

[prev_button](../d4_la_breast_cancer/readme.html) [up_button](../canvas.html) [next_button](../d6_eq_manip/readme.html)

# 線形代数のイメージ

|                                 |                            |
|---------------------------------|----------------------------|
| ![](./draw_four_spaces.004.png) | ![](./four_spaces.005.png) |

線形代数の計算を提供するpackageはnumpyだけでなく， sympyもあります． こちらの方が見た目を綺麗にできるので， ちょっとした数学的な事柄を理解するのに重宝します． これを使って行列のshape, 基本４空間，QR分解によるフィッティングを 理解してもらいます．

# 今週提出の課題

|  |  |  |
|----|----|----|
| 先週の宿題(提出不要) | [file:./linear_algebra_sympy.ipynb](./linear_algebra_sympy.ipynb) | [github](https://github.com/daddygongon/symbolic_math_public/blob/main/d5_la_basic/linear_algebra_sympy.ipynb) |
| 先週の宿題(要提出) | [file:./four_spaces_qr.ipynb](./four_spaces_qr.ipynb) | [github](https://github.com/daddygongon/symbolic_math_public/blob/main/d5_la_basic/four_spaces_qr.ipynb) |
| 先週の宿題解答例 | [file:./four_spaces_qr_ans.ipynb](./four_spaces_qr_ans.ipynb) | [github](https://github.com/daddygongon/symbolic_math_public/blob/main/d5_la_basic/four_spaces_qr_ans.ipynb) |
| グループ課題 | [file:./gw4_svd_vs_qr_sp.ipynb](./gw4_svd_vs_qr_sp.ipynb) | [github](https://github.com/daddygongon/symbolic_math_public/blob/main/d5_la_basic/gw4_svd_vs_qr_sp.ipynb) |
| 解答例 | <file:./gw4_svd_vs_qr_sp_ans.ipynb> | [github](https://github.com/daddygongon/symbolic_math_public/blob/main/d5_la_basic/gw4_svd_vs_qr_sp_ans.ipynb) |

# 次週提出宿題

|  |  |  |
|----|----|----|
| 次の提出課題の参考資料 | [file:../d6_eq_manip/eq_manip.ipynb](../d6_eq_manip/eq_manip.ipynb) | [github](https://github.com/daddygongon/symbolic_math_public/blob/main/d6_eq_manip/eq_manip.ipynb) |
| （次週提出の)宿題 | [file:../d6_eq_manip/center_exams.ipynb](../d6_eq_manip/center_exams.ipynb) | [github](https://github.com/daddygongon/symbolic_math_public/blob/main/d6_eq_manip/center_exams.ipynb) |

参考資料

- [行列の４基本部分空間(Strang21_four_basic_subspaces.pdf)](https://kwanseio365-my.sharepoint.com/:b:/g/personal/cru32369_kwansei_ac_jp/IQCOB6Hl1QqUSqtKEtfjXRzjAfKLLc5bwzuH5RUKrHLTwKE?e=Uci1tX)
- [主成分分析の解説(Strang21_principal_comp_ana.pdf)](https://kwanseio365-my.sharepoint.com/:b:/g/personal/cru32369_kwansei_ac_jp/IQDguVW_LQ4ISrubHvGqRx9JAVQ_UpqEeh753Kx-yn5se4g?e=iag40I)
