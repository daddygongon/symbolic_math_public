---
author: Shigeto R. Nishitani
css: .style_w_link_button.css
lang: ja
title: Transformer層
---

[prev_button](../c3_linear_algebra_core/readme.html) [up_button](../intro_info_26s.html) [next_button](../c1_outline/readme.html)

|                       |
|-----------------------|
| ![](./dummy_icon.png) |

# Turn 1 : 1ヘッドが64成分になる理由

## user =\> Bob \<2026-12-14 Mon 14:53\>

q11_llm_attention_demo.ipynbの問２でQKVSAHを計算させているけど，64成分になるのはなぜ？

## codex =\> Raphael \<2026-12-14 Mon 14:53\>

64成分になるのは，このGPT-2の埋め込み次元768を，12個のAttentionヘッドに分割しているためです．

``` math
 d_k=\frac{d_{\mathrm{model}}}{n_{\mathrm{head}}} =\frac{768}{12}=64 
```

したがって，第1ヘッドだけを取り出す問2では，各トークンの $`Q,K,V`$ は64成分です．入力は5トークンなので，形状は次のようになります．

- $`Q,K,V`$：$`5\times64`$
- $`S=QK^\mathsf{T}/\sqrt{64}`$：$`5\times5`$
- $`A=\operatorname{softmax}(S)`$：$`5\times5`$
- $`H=AV`$：$`5\times64`$

つまり，厳密には $`Q,K,V,H`$ が各ヘッド内で64成分であり，$`S,A`$ は「5個の入力位置どうしの関係」を表すため $`5\times5`$ です．

12ヘッドそれぞれが64成分の結果を作り，最後に連結すると，

``` math
 12\times64=768 
```

となって，元の埋め込み次元768に戻ります．ノートブック中の

``` python
d_k = model.config.n_embd // n_heads
```

が，まさに $`768\div12=64`$ を計算している箇所です．

# Turn 2 : 文章長とベクトル次元の関係

## user =\> Bob \<2026-12-14 Mon 14:53\>

これって，長い文章になると減るということ？

## codex =\> Raphael \<2026-12-14 Mon 14:53\>

いいえ，文章が長くなっても64成分は減りません．64は文章の長さではなく，モデルの設計で固定された「1ヘッド当たりのベクトル次元」です．

文章が $`N`$ トークンになった場合，形状は次のように変わります．

- $`Q,K,V,H`$：$`N\times64`$
- $`S,A`$：$`N\times N`$

例えば100トークンなら，

``` math
 Q,K,V,H:\ 100\times64,\qquad S,A:\ 100\times100 
```

です．増えるのはベクトルの本数と，トークン間の組合せです．各ベクトルの64成分は変わりません．

特に $`S,A`$ は文章長 $`N`$ に対して $`N^2`$ 個の要素を持つため，文章が長くなるとAttentionの計算量やメモリ使用量が急激に増えます．これが通常のAttentionで長文処理が重くなる主な理由です．

# Turn 3 : ヘッド数を決める要因

## user =\> Bob \<2026-12-14 Mon 14:53\>

n_headは何で決まる？

## codex =\> Raphael \<2026-12-14 Mon 14:53\>

$`n_{\text{head}}`$ は，モデルを設計するときに人が決めるハイパーパラメータです．学習中や文章の長さによって自動的に変化する値ではありません．

この日本語GPT-2では，

``` math
 d_{\text{model}}=768,\qquad n_{\text{head}}=12 
```

と設計されているため，1ヘッドの次元は

``` math
 d_k=\frac{768}{12}=64 
```

になります．

設計時には，主に次の点を考えて $`n_{\text{head}}`$ を選びます．

- $`d_{\text{model}}`$ を割り切れること
- 複数の異なる関係を並行して捉えられること
- 各ヘッドの次元が小さくなりすぎないこと
- 計算速度やメモリ効率がよいこと

たとえば $`d_{\text{model}}=768`$ を固定すると，

| $`n_{\text{head}}`$ | 1ヘッドの次元 |
|---------------------|---------------|
| 6                   | 128           |
| 12                  | 64            |
| 24                  | 32            |

ヘッドを増やせば常に性能が上がるわけではありません．ヘッド数を増やすと別々の観点で情報を参照しやすくなる一方，1ヘッド当たりの表現力は小さくなります．

なお，学習によって変化するのは各ヘッドの $`Q,K,V`$ を作る重みです．ヘッド数そのものは，通常は学習開始から終了まで12のままです．

# Turn 4 : 埋め込み次元の意味

## user =\> Bob \<2026-12-14 Mon 14:53\>

埋め込み次元って何？　これもhyper parameter?

## codex =\> Raphael \<2026-12-14 Mon 14:53\>

はい，埋め込み次元 $`d_{\text{model}}`$ も，モデル設計時に決めるハイパーパラメータです．

埋め込み次元とは，簡単に言えば「各トークンを何個の数値で表現するか」です．このGPT-2では，

``` math
 d_{\text{model}}=768 
```

なので，「日本」や「首都」といった各トークンを768個の数値からなるベクトルで表します．

``` math
 \text{「日本」}\longrightarrow [x_1,x_2,\ldots,x_{768}] 
```

768個の数値そのものは学習によって決まりますが，「768個で表す」という大きさは設計者があらかじめ決めます．つまり，

- 埋め込み次元768：ハイパーパラメータ
- 768個の具体的な数値：学習されるパラメータ

という違いです．

この768次元のベクトルは，各層を通る間も基本的に768次元のままです．Attentionでは一時的に12ヘッドへ分けられ，

``` math
 768=12\times64 
```

となります．各ヘッドが64次元で処理した結果を再び連結して，768次元へ戻します．

埋め込み次元を大きくすると，トークンの意味や文脈をより豊かに表現できる可能性がありますが，モデルのパラメータ数，計算量，必要メモリも増加します．したがって，性能と計算コストのバランスを考えて決められます．

# Turn 5 : Transformer層とQKVの関係

## user =\> Bob \<2026-12-14 Mon 14:53\>

ここでいう各層はQKVなど？

## codex =\> Raphael \<2026-12-14 Mon 14:53\>

いいえ．$`Q,K,V,S,A,H`$ は「層そのもの」ではなく，各Transformer層の中でAttentionを計算するときに作られる途中の値です．

このGPT-2では，Transformer層が12層重なっています．各層の中で，おおむね次の処理を行います．

``` math
 \text{入力ベクトル} \rightarrow \text{LayerNorm} \rightarrow \text{Attention} \rightarrow \text{残差接続} \rightarrow \text{LayerNorm} \rightarrow \text{MLP} \rightarrow \text{残差接続} 
```

Attention部分の内部が，

``` math
 X\rightarrow Q,K,V\rightarrow S\rightarrow A\rightarrow H 
```

です．具体的には，

``` math
 Q=XW_Q,\qquad K=XW_K,\qquad V=XW_V 
```

``` math
 S=\frac{QK^\mathsf{T}}{\sqrt{d_k}},\qquad A=\operatorname{softmax}(S),\qquad H=AV 
```

となります．

したがって，全体像は次のようになります．

``` text
トークン
  ↓
埋め込みベクトル
  ↓
Transformer第1層 ─ Attention（Q,K,V,S,A,H）＋ MLP
  ↓
Transformer第2層 ─ Attention（Q,K,V,S,A,H）＋ MLP
  ↓
       …
  ↓
Transformer第12層 ─ Attention（Q,K,V,S,A,H）＋ MLP
  ↓
次トークンのスコア
```

つまり，$`Q,K,V,S,A,H`$ は各層で新しく計算されます．第1層の $`Q`$ と第2層の $`Q`$ は，入力も重みも異なるため別の値です．

ノートブックの

``` python
layer, head = 0, 0
```

は，「12層のうち第1層，その中の12ヘッドのうち第1ヘッドを見る」という意味です．

# Turn 6 : RNNの隠れ層との対応

## user =\> Bob \<2026-12-14 Mon 14:53\>

Transformer層というのは，RNNのhidden layer見たなイメージ？

## codex =\> Raphael \<2026-12-14 Mon 14:53\>

だいたいはそのイメージでよいです．ただし，RNNの「時刻方向のhidden state」とTransformerの「層方向の表現」は区別すると分かりやすいです．

RNNでは，文章を左から順番に処理し，隠れ状態 $`h_t`$ を次の時刻へ渡します．

``` math
 h_t=f(x_t,h_{t-1}) 
```

``` text
日本 → の → 首都 → は → どこ
       h₁ → h₂ → h₃ → h₄ → h₅
```

一方，Transformerでは各トークンが768次元のベクトルを持ち，Attentionを使って他の位置の情報を取り込みながら，層ごとに表現を更新します．

``` math
 X^{(\ell+1)} =\operatorname{TransformerLayer}_{\ell}(X^{(\ell)}) 
```

``` text
各トークンの埋め込み
        ↓
第1 Transformer層で更新
        ↓
第2 Transformer層で更新
        ↓
       …
        ↓
第12 Transformer層で更新
```

したがって，対応関係としては，

- Transformer層 ≒ 積み重ねたRNNの各hidden layer
- 各層が出力する768次元ベクトル ≒ hidden representation
- $`Q,K,V`$ など ≒ 各層の内部計算

と考えられます．

大きな違いは，RNNが前の時刻の隠れ状態を順番に受け渡すのに対し，TransformerはAttentionによって複数のトークン間の関係を直接計算する点です．GPTでは未来を見ないようにマスクしますが，参照可能な過去のトークンはAttentionでまとめて扱えます．

なお，ライブラリで ​`output_hidden_states=True`​ としたときの ​`hidden_states`​ は，各Transformer層の前後にある「各トークンの768次元表現」を指します．$`Q,K,V`$ は，そのhidden representationから各層内で一時的に作られる値です．

# Turn 7 : 各層で行うAttention計算

## user =\> Bob \<2026-12-14 Mon 14:53\>

All you need is attentionでRNNなしのATTENtion計算でlinearlizeしてたと思いますが，これは各transformer層でやってたということですか？

## codex =\> Raphael \<2026-12-14 Mon 14:53\>

はい，その理解で合っています．「Attention Is All You Need」では，RNNによる時刻方向の繰り返しを使わず，各Transformer層でAttentionを計算します．

この日本語GPT-2なら，12個のTransformer層それぞれで，

``` math
 X^{(\ell)} \rightarrow Q^{(\ell)},K^{(\ell)},V^{(\ell)} \rightarrow A^{(\ell)} \rightarrow H^{(\ell)} 
```

という計算を行います．各層は固有の学習済み重み $`W_Q^{(\ell)},W_K^{(\ell)},W_V^{(\ell)}`$ を持ちます．

``` math
 Q^{(\ell)}=X^{(\ell)}W_Q^{(\ell)},\quad K^{(\ell)}=X^{(\ell)}W_K^{(\ell)},\quad V^{(\ell)}=X^{(\ell)}W_V^{(\ell)} 
```

そして，AttentionとMLPを通った出力が次の層への入力になります．

``` text
埋め込み X⁽⁰⁾
  ↓
第1層：Attention → MLP
  ↓ X⁽¹⁾
第2層：Attention → MLP
  ↓ X⁽²⁾
 …
  ↓
第12層：Attention → MLP
  ↓ X⁽¹²⁾
次トークン予測
```

ノートブックで見ているのは，

``` python
layer, head = 0, 0
```

なので，第1層の第1ヘッドだけです．実際には第1層だけでなく，12層すべてで12ヘッドのAttentionが計算されています．

「並列化」については，次の区別が重要です．

- RNN：トークンを $`1\rightarrow2\rightarrow3`$ と順番に処理する
- Transformerの学習：文章内の全トークンについて，各層のAttentionを行列計算で並列に計算できる
- Transformerの層：第1層の出力が第2層の入力になるので，層同士は順番に計算する
- GPTの文章生成：次のトークンを出してから，それを使ってさらに次を出すため，生成自体はトークンごとに逐次的

つまり，「トークン位置方向では並列化できるが，層方向と文章生成方向には順序がある」ということです．また，GPTは原論文のTransformerのうち，未来を見ないCausal Attentionを使うデコーダ型の部分を中心に構成したモデルです．

# Turn 8 : 会話のOrg形式での保存

## user =\> Bob \<2026-12-14 Mon 14:53\>

このchatをsave-chat-to-orgでdc_attention/readme_transformer_layer.orgに保存して

## codex `> Raphael <2026-12-14 Mon 14:53> 会話全8ターンを =dc_attention/readme_transformer_layer.org` に保存しました．
