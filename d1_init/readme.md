---
author: Shigeto R. Nishitani
css: .style_w_link_button.css
lang: ja
title: d1_0922 initial
---

[prev_button](../d13_final_exam/readme.html) [up_button](../canvas.html) [next_button](../d2_log/readme.html)

|                        |
|------------------------|
| ![](./d1_init.001.png) |

| date | 参考資料 | 宿題 |
|----|----|----|
| d1_0925_intro | [ペア同意書](pair_agreement.docx) |  |
|  | [c1_install](https://kwanseio365-my.sharepoint.com/:b:/g/personal/cru32369_kwansei_ac_jp/ETMXnjOHKZtNvRx1i4eYFKoByg9nVEzABi2xbEQSbhxbgA?e=d28wk9) [c2_python](https://kwanseio365-my.sharepoint.com/:b:/g/personal/cru32369_kwansei_ac_jp/EUASKW9Xlx1JhzB8gytVmzEBJpc2xJ97dasYydlVwIR6Zw?e=Lfhxle) |  |
|  | [20年度ペア試験](20_pair.ipynb) ( [viewer](https://nbviewer.org/github/daddygongon/jupyter_num_calc/blob/main/symbolic_math/./group_works/20_pair.ipynb) ) | [first_leaf](https://nbviewer.org/github/daddygongon/jupyter_num_calc/blob/main/symbolic_math/./ipynb_txt/first_leaf.ipynb) |

# 宿題

- python, jupyter notebookをBYODにinstall
- 「ペア同意書」は来週提出してください．
- 来週までにfirst_leafをやってきてください．
  - 提出は来週の課題とともに1チーム一つです．

# jupyter notebookの新設定

## table of contents

原因はほぼ判明しました．

- 新しいAnaconda：Notebook 7.5.7，JupyterLab 4.5.9
- 古いAnaconda：Notebook 6.5.2
- 旧設定には=toc2/main: true=が残っている
- しかし，旧=toc2=拡張本体は新環境に存在しない

Notebook 7では旧=toc2=を再インストールする必要はありません．目次は標準機能として組み込まれています．一方，Notebook 6用の拡張機能はNotebook 7とは互換性がありません．[Notebook 7公式説明](https://jupyter-notebook.readthedocs.io/en/v7.5.1/migrating/frontend-extensions.html)

まず，ノートブックを開いた状態で次を試してください．

1.  上部メニューの=View=を開く．
2.  =Show Left Sidebar=があれば選択する．
3.  =Table of Contents=を選択する．

または，=Control + Shift + K=で目次パネルを直接開けます．目次はNotebook 7で標準搭載され，通常は左サイドバーに表示されます．[Jupyter公式説明](https://jupyter-notebook.readthedocs.io/en/v7.0.0/notebook_7_features.html)

なお，現在は新旧2つのAnacondaが残っています．

- 新：`/opt/anaconda3`
- 旧：`/Users/bob/anaconda3`

今後の環境混在を避けるため，どちらからJupyterを起動しているかは意識した方がよさそうです．まずは=View=メニューに=Table of Contents=があるか確認してください．
