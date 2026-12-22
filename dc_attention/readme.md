---
author: Shigeto R. Nishitani
css: .style_w_link_button.css
lang: ja
title: 課題12日(dc)目 Attention機構と重みの学習
---

[prev_button](../d11_regression/readme.html) [up_button](../canvas.html) [next_button](../d13_final_exam/readme.html)

|                       |
|-----------------------|
| ![](./dummy_icon.png) |

# 今週提出の課題

実モデルのデモで，入力をトークンに分け，Attention機構を使って次のトークンを予測する流れを見ます． 提出課題では，前回のロジスティック回帰で使った確率の計算から始め，体育館の会話を例に，Attention機構の出力が返事の予測にどう使われるかを確かめます．

|  |  |  |  |
|----|----|----|----|
| LUNAへ(pdfも) | 先週からの宿題(実モデルのデモ) | [q11_llm_attention_demo.ipynb](./q11_llm_attention_demo.ipynb) | [GitHub](https://github.com/daddygongon/symbolic_math_public/blob/main/dc_attention/q11_llm_attention_demo.ipynb) |
| LUNAへ(pdfも) | 提出課題 | [q6_for_attention.ipynb](./q6_for_attention.ipynb) | [GitHub](https://github.com/daddygongon/symbolic_math_public/blob/main/dc_attention/q6_for_attention.ipynb) |
| 教卓へ(手書き) | 提出用紙（まとめ，+2） | [file:q6_attention_ans_sheet_trial.pdf](q6_attention_ans_sheet_trial.pdf) |  |
| 提出なし | 参考資料（連鎖率） | [Raschka_LLM_A1_PyTorch](https://kwanseio365-my.sharepoint.com/:b:/g/personal/cru32369_kwansei_ac_jp/cQq-lWzphBAGTZTh-6-RA3jtEgUDGG4WSpRqu4ssbgzDyeSUag) |  |
| 上と同じ | 提出用紙 答案 | [ans_sheet.pdf](q6_attention_ans_sheet_example.pdf) |  |
| 上と同じ | 提出課題答案 | [file:./q6_for_attention_ans.ipynb](./q6_for_attention_ans.ipynb) | [GitHub](https://github.com/daddygongon/symbolic_math_public/blob/main/dc_attention/q6_for_attention_ans.ipynb) |

1.  問1では，閲覧時間から会員登録の確率を求めてグラフにし，実際の結果に割り当てた確率から損失を計算します．長時間閲覧しても登録しなかった場合を使って，大きな損失が起こる確率も考えます．
2.  問2では，体育館の午前・午後の質問と，午前の案内1件からQ・Kを作り，照合スコアとAttention係数を求めます．手描きのマス目を使い，照合スコアが違っても，どちらの質問も同じ案内を100％参照する理由を説明します．
3.  問3では，午後の案内を加え，質問ごとに2件の案内をどの割合で使うかを手描きのマス目で比べます．案内から作った値Vをその割合で混ぜ，質問ごとの特徴量を求めます．
4.  問4では，特徴量から係員の「はい」「いいえ」の確率を求めます．正しい返事に割り当てた確率から平均損失を計算し，連鎖律で出力層の重みの平均勾配を求めます．
5.  問5では，平均勾配を使って重みを1回更新します．更新前後の予測と平均損失を比べ，平均損失の曲線に更新前後の点を重ねて変化を確かめます．

# rinna/japanese-gpt2-small

|  |  |  |
|----|----|----|
| 実モデルのデモ | [q11_llm_attention_demo.ipynb](./q11_llm_attention_demo.ipynb) | [GitHub](https://github.com/daddygongon/symbolic_math_public/blob/main/dc_attention/q11_llm_attention_demo.ipynb) |

この内容に関するchatです．

|                                                                       |
|-----------------------------------------------------------------------|
| [file:./readme_transformer_layer.org](./readme_transformer_layer.org) |
| [file:./readme_mlp.org](./readme_mlp.org)                             |

そのうち理解できるようになります．多分．
