---
author: Shigeto R. Nishitani
css: .style_w_link_button.css
lang: ja
title: d2_0929 対数
---

[prev_button](../d1_init/readme.html) [up_button](../canvas.html) [next_button](../d3_diff_int/readme.html)

|                       |
|-----------------------|
| ![](./dummy_icon.png) |

# d2_0929 対数(log)

## 教材(ipynbs)

| 項目 | ipynb files | viewer |
|----|----|----|
| グループ課題 | [file:gw1_exp_log.ipynb](gw1_exp_log.ipynb) | [nbviewer](https://nbviewer.org/github/daddygongon/jupyter_num_calc/blob/main/symbolic_math/./group_works/gw1_exp_log.ipynb) |
| 補足資料 | [file:functions.ipynb](functions.ipynb) | [nbviewer](https://nbviewer.org/github/daddygongon/jupyter_num_calc/blob/main/symbolic_math/./ipynb_txt/functions.ipynb) |
| 補足資料 | [file:equals.ipynb](equals.ipynb) | [nbviewer](https://nbviewer.org/github/daddygongon/jupyter_num_calc/blob/main/symbolic_math/./ipynb_txt/equals.ipynb) |
| （次週提出の)宿題 | [file:differential.ipynb](differential.ipynb) | [nbviewer](https://nbviewer.org/github/daddygongon/jupyter_num_calc/blob/main/symbolic_math/./ipynb_txt/differential.ipynb) |
| （次週提出の)宿題 | [file:integral.ipynb](integral.ipynb) | [nbviewer](https://nbviewer.org/github/daddygongon/jupyter_num_calc/blob/main/symbolic_math/./ipynb_txt/integral.ipynb) |
| 解答例 | [file:gw1_exp_log_ans.ipynb](gw1_exp_log_ans.ipynb) | [nbviewer](https://nbviewer.org/github/daddygongon/jupyter_num_calc/blob/main/symbolic_math/./gw_ans/gw1_exp_log_ans.ipynb) |

## 注意

- 課題提出(d2_0929)
  - 参考資料を横目で見ながら，今週(d2_0929_log)の提出課題を仕上げてください．
  - 先週の宿題(first_leaf.ipynb)とともに，LUNAへグループで一人がpdfとipynbをあげてください．
  - 相方の名前と学籍番号を提出ファイルの先頭に忘れずに記入しておいてください．
  - 締め切りは今日(9/29)の夜中の12時です．
- pdfでの出力
  1.  File -\> Save and Export as -\> html
  2.  保存されたhtmlをブラウザで開いて
  3.  ブラウザ側で印刷(Ctrl-p) -\> 印刷画面でpdf保存

# install error

## user

再インストールしてjupyterを立ち上げ，newを選んだところ， File Save Error for Untitlle.ipynbと出て， Failed to fetchと表示されています．何が悪いんでしょう？

だったんですが，意外と深いところのエラーでした

## user

Anaconda promptでjupyter notebookを打ち込んだところ， browserが立ち上がりました． しかし，Saving file at Untitled1.ipynbにおいて， Bad file desciptorとなっています． epoll.cpp:73です

## gemini

pyzmq (ZeroMQ) というパッケージと Windows環境の相性問題（またはユーザー名が原因の問題）

と特定．

## user

ごちゃごちゃやってたんですが，

python 3.14.6だと伝えたところ

## answer

``` example
pip install pyzmq --only-binary=:all: --upgrade --pre
```

で解決．やれやれ
