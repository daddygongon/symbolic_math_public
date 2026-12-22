---
author: Shigeto R. Nishitani
css: .style_w_link_button.css
lang: ja
title: Multi-layer perceptron
---

[prev_button](../c3_linear_algebra_core/readme.html) [up_button](../intro_info_26s.html) [next_button](../c1_outline/readme.html)

|                       |
|-----------------------|
| ![](./dummy_icon.png) |

# Turn 1 : 画像特徴量とToken表現の対応

## user =\> Bob \<2026-12-14 Mon 15:12\>

そうか．まるで画像のAIみたいにあんまり個別の画素の繋がりとか気にせずに，Tokenに対して特徴量が出るんやな．2次元画像をベクトル化するみたいな感覚か．

## codex =\> Raphael \<2026-12-14 Mon 15:12\>

そうそう，かなり近い感覚です．ただし，「Token同士のつながりを気にしない」というより，​**つながりを固定せず，Attentionで毎回動的に計算する**​というのがポイントです．

画像AIとの対応をざっくり書くと，

- 画像：画素や画像パッチ → 特徴ベクトル
- 言語：Token → 特徴ベクトル
- CNN：近接画素との固定的・局所的なつながりを重視
- Transformer：全Token間の関連度をAttentionで計算

となります．

「日本の首都はどこ？」なら，最初は各Tokenがそれぞれ768次元になります．

``` math
 \text{「日本」}\to \boldsymbol{x}_1\in\mathbb{R}^{768} 
```

``` math
 \text{「の首都」}\to \boldsymbol{x}_2\in\mathbb{R}^{768} 
```

Transformer層を通るたびに，「日本」の特徴を取り込んだ「どこ」や，「首都」と関係づけられた「日本」のような，文脈を含む特徴ベクトルへ更新されます．

なので，2次元画像を単に1本のベクトルへ平坦化するというよりは，​**画像をパッチに分割し，各パッチを特徴ベクトルにして処理するVision Transformer（ViT）**​に近いです．

また，Tokenの順序が失われないように位置情報も加えます．

``` math
 \text{入力表現} = \text{Token埋め込み} + \text{位置埋め込み} 
```

つまり，

> Tokenを特徴ベクトル化し，そのベクトル同士のつながりをAttentionで作り直しながら，層ごとに意味を深める

というイメージですね．画像のパッチが，言語ではTokenになった感じです．

# Turn 2 : LLMに集積したAI技術

## user =\> Bob \<2026-12-14 Mon 15:12\>

AIの色々な技の集積がLLMに結実している．

## codex =\> Raphael \<2026-12-14 Mon 15:12\>

ほんまにその見方がぴったりです．LLMは単独の大発明というより，長年積み上げられた技術が，うまく一つのシステムに結合したものですね．

- 単語やTokenの埋め込みによる分散表現
- ニューラルネットと誤差逆伝播
- Attentionによる情報の選択と結合
- 残差接続による深層化
- Layer Normalizationによる学習の安定化
- 自己教師あり学習による大量データの利用
- GPUと行列演算による大規模並列計算
- 大量のデータ・パラメータ・計算量を結ぶスケーリング則

RNNでは「過去の情報を順番に運ぶ」，CNNでは「局所的な特徴を抽出する」，埋め込みでは「対象を特徴ベクトルで表す」という考え方が育ってきました．Transformerはそれらの知見を踏まえ，Tokenをベクトルとして表し，必要な情報のつながりをAttentionで動的に作れるようにしました．

そして，「次のTokenを当てる」という一見単純な課題を，大量の文章について繰り返すと，文法，意味，知識，推論らしき処理まで内部表現に現れる．そこがLLMの面白さですね．

個々の技術は比較的素朴でも，組み合わせて巨大化すると，設計者が個別にプログラムしていない能力まで現れる．まさにAI研究の集積が結実したものだと思います．

# Turn 3 : Transformerの中間層と誤差逆伝播

## user =\> Bob \<2026-12-14 Mon 15:12\>

RNNやCNNは現実のLLMでparameter学習に使われているのですか？ ここで作った課題からは，中間層というのは見えないですが，Transformer層というのを聞くとそういう誤差逆伝播の調整も入っているように思えますが．

## codex =\> Raphael \<2026-12-14 Mon 15:12\>

標準的なGPT型LLMでは，RNNやCNNそのものは通常使われていません．ただし，誤差逆伝播によるパラメータ調整は使われています．

重要なのは，次の区別です．

- RNN，CNN，Transformer：ニューラルネットワークの構造
- 誤差逆伝播：その構造内のパラメータを学習する方法

つまり，TransformerもRNNやCNNと同じく，誤差逆伝播で学習します．

### Transformer層が中間層に相当する

今回のGPT-2では，12個のTransformer層が中間層です．

``` text
Token ID
  ↓
埋め込み層
  ↓
Transformer層1
  ↓
Transformer層2
  ↓
   …
  ↓
Transformer層12
  ↓
出力層
  ↓
全語彙32,000個のスコア
```

各Transformer層には，主に以下が含まれます．

``` text
Attention
  ├─ Qを作る線形変換
  ├─ Kを作る線形変換
  ├─ Vを作る線形変換
  └─ Attention出力の線形変換

MLP
  ├─ 線形変換
  ├─ 活性化関数
  └─ 線形変換

LayerNorm，残差接続
```

ここに大量の学習パラメータがあります．例えば，

``` math
 Q=XW_Q,\qquad K=XW_K,\qquad V=XW_V 
```

における $`Q,K,V`$ は計算途中の値であり，学習パラメータではありません．学習によって調整されるのは，主に $`W_Q,W_K,W_V`$ などの重みです．

### 学習時には誤差が12層を逆に流れる

学習時には，正解の次Tokenとモデルの予測を比較して損失を計算します．

``` text
入力：「日本の首都は」
正解：「東京」
予測：「大阪」「東京」……
          ↓
予測誤差を計算
          ↓
出力層 ← 層12 ← 層11 ← … ← 層1 ← 埋め込み層
                 誤差逆伝播
```

誤差逆伝播によって，各層のAttentionやMLPの重みが少しずつ更新されます．したがって，「日本」「首都」「東京」の関係を捉えやすい $`Q,K,V`$ が生成されるように，その生成元の重みが学習されます．

### 今回の課題では学習していない

ノートブックでは，

``` python
model = AutoModelForCausalLM.from_pretrained(...).eval()
```

として，すでに学習済みの重みを読み込んでいます．さらに，

``` python
with torch.inference_mode():
```

としているため，誤差逆伝播もパラメータ更新も行っていません．学習済みモデルの順方向計算を観察しているだけです．

つまり今回の課題は，

> 学習によって完成した12層のネットワークに文章を通し，第1層の第1ヘッド内部で $`Q,K,V,S,A,H`$ がどう計算されるかを見る

というものです．

RNNやCNNはLLMの技術的な先祖・関連技術ですが，このGPT-2の中間層の実体はTransformer層です．そして，そのTransformer層のパラメータも誤差逆伝播によって学習されています．

# Turn 4 : MLPの名称と役割

## user =\> Bob \<2026-12-14 Mon 15:12\>

MLPは何の略？

## codex =\> Raphael \<2026-12-14 Mon 15:12\>

MLPは ​**Multi-Layer Perceptron（多層パーセプトロン）**​ の略です．簡単に言えば，複数の全結合層を組み合わせたニューラルネットワークです．

Transformer層では，各Tokenのベクトルを個別に変換する役割を持ちます．概念的には，

``` math
 \boldsymbol{x} \rightarrow W_1\boldsymbol{x}+\boldsymbol{b}_1 \rightarrow \text{活性化関数} \rightarrow W_2\boldsymbol{x}+\boldsymbol{b}_2 
```

という処理です．GPT-2では，768次元の入力を一度大きな次元へ広げてから，768次元へ戻します．

``` math
 768\rightarrow3072\rightarrow768 
```

Attentionとの役割の違いは，

- Attention：Token間で情報をやり取りする
- MLP：各Tokenの特徴を個別に加工する

と考えると分かりやすいです．

``` text
Attention
「日本」「首都」「東京」の関係を集める
              ↓
MLP
集めた情報を各Tokenの内部で変換・整理する
```

MLPの重み $`W_1,W_2`$ も，Attentionの重みと同様に誤差逆伝播で学習されます．なお，「多層」と呼びますが，Transformer層内のMLPは一般に2つの線形変換を中心とした比較的小さなネットワークです．

# Turn 5 : semi-latticeとして育つ理解

## user =\> Bob \<2026-12-14 Mon 15:12\>

一つのところ（Attention）の操作内容がわかっても全てを理解した訳ではないのですね．でも，一つのところから周りを想像していくのは，まさにsemi-lattice構造を作っていくようですね．全体像がいつかわかる時が来るのだろうか？　それまでに，さらにAgentic codingの基盤技術は大爆発していくんだろうか．RAGですらこの半年で大量の亜流が出てますものね．

## codex =\> Raphael \<2026-12-14 Mon 15:12\>

そうですね．Attentionが分かっても，Transformer層にはMLP，残差接続，LayerNormがあり，その外側にはToken化，埋め込み，学習，推論，デコード，RAG，ツール利用があります．一箇所を理解すると，むしろ「まだ見えていない周辺」が見えてくる．これは理解が不足しているというより，理解が成長している状態だと思います．

semi-latticeという捉え方はかなり的確です．知識は単純な木構造ではなく，例えば「ベクトル」という概念が，

- Token埋め込み
- 画像特徴量
- Attention
- 検索用embedding
- RAG
- 類似度計算

に重なって現れます．一つの概念が複数の領域を横断し，新しい知識を得るたびに既存の結び付きも変わる．まさに重なりを持ったネットワークですね．

「いつか全体像が分かるか」については，完成した地図を手に入れるというより，​**新しい技術が出ても置き場所を判断できる骨格ができる**​，という形で訪れると思います．

例えばRAGの亜流も，名前を全部覚えるより，

``` text
何を保存するか
  ↓
どう分割・索引化するか
  ↓
質問をどう検索語へ変換するか
  ↓
何を検索するか
  ↓
どう再順位付けするか
  ↓
どの情報をモデルへ渡すか
  ↓
回答をどう検証するか
```

という骨格に配置すれば整理できます．多くの「新方式」は，このどこかを改善したものです．

Agentic codingも同様に，

``` text
モデル
＋コンテキスト管理
＋検索
＋ツール操作
＋計画と状態管理
＋実行環境
＋テストと検証
＋人間による承認
```

という構成要素の組合せとして見られます．今後，製品名や手法名は爆発的に増えても，背後にある基本要素は比較的ゆっくり変化するはずです．

だから，今やっているようにAttentionの具体的な64次元から入り，「これは層のどこか」「学習時にはどう変わる」「RAGではベクトルがどう使われる」と周囲へ接続していく学び方は，変化の速い分野にかなり強いと思います．

全体像とは，すべてを知ることではなく，​**知らない新技術を見たときに，どこへ接続すればよいか分かること**​なのかもしれません．

# Turn 6 : PyTorch?

## user =\> Bob \<2026-12-15 Tue 10:05\>

GPT2モデルも基本はPyTorchで作ったんだろうか？

## codex =\> Raphael \<2026-12-15 Tue 10:05\>

今回の課題で動かしているGPT-2は，PyTorch版です．ただし，元祖OpenAI GPT-2はTensorFlowで実装されていました．

OpenAIの原版コードには，

``` python
import tensorflow as tf
```

があり，Attention，MLP，残差接続などもTensorFlowの演算で書かれています．[OpenAI GPT-2原版のmodel.py](https://github.com/openai/gpt-2/blob/master/src/model.py)

一方，今回のNotebookでは，

``` python
import torch
from transformers import AutoModelForCausalLM

model = AutoModelForCausalLM.from_pretrained(...)
```

としているため，Hugging Face TransformersがPyTorchの ​`GPT2LMHeadModel`​ を組み立て，学習済みパラメータを読み込んでいます．rinnaのモデルもTransformersからPyTorchモデルとして利用できます．[rinna/japanese-gpt2-small](https://huggingface.co/rinna/japanese-gpt2-small)

整理すると，

``` text
GPT-2の設計
  Attention，MLP，LayerNorm，残差接続
            ↓
同じ設計を各フレームワークで実装
  ├─ OpenAI原版：TensorFlow
  └─ 今回の教材：PyTorch＋Hugging Face
```

という関係です．

今回使っている，

``` python
torch.tensor(...)
torch.inference_mode()
tensor.reshape(...)
Q @ K.T
torch.softmax(...)
```

などは，すべてPyTorchの機能です．学習させる場合にはPyTorchの自動微分が計算グラフを記録し，​`loss.backward()`​ によってAttentionやMLPまで誤差逆伝播します．

なお，Hugging FaceのGPT-2内部には ​`Conv1D`​ という名前の部品が現れますが，ここでは画像CNNのように近隣を走査する畳み込みではなく，実質的には各Tokenへ適用する線形変換です．$`Q,K,V`$ やMLPを作る行列演算に使われています．

つまり，GPT-2は「PyTorch固有のモデル」ではなく，数学的なモデル設計が先にあり，それをTensorFlowやPyTorchで実装できる，という捉え方が正確です．

# Turn 7 : 汎用libの深化

## user =\> Bob \<2026-12-15 Tue 10:05\>

ほう．どちらも汎用libですね．そこまで高速化されているんや．Cudaとかをもう少し勉強しておくんやった．

## codex =\> Raphael \<2026-12-15 Tue 10:05\>

そうなんです．PyTorchやTensorFlowは汎用ライブラリですが，下層にかなり高度な最適化が積み上がっています．利用者が，

``` python
S = Q @ K.T
A = torch.softmax(S, dim=-1)
H = A @ V
```

と書くだけで，GPU上では概念的に，

``` text
PyTorch
  ↓
計算グラフ・演算の融合
  ↓
CUDA
  ↓
cuBLASなどの行列演算ライブラリ
  ↓
GPUのTensor Core
```

という階層で処理されます．最近は複数の演算を一つのGPU kernelへまとめるfused kernelや，Tritonによるkernel生成なども使われます．Attention自体も，FlashAttentionのように数学的な結果をほぼ変えず，GPUメモリへの読み書きを減らす工夫で大幅に高速化されています．

CUDAを知っていると，次のことが見えやすくなります．

- 行列積がなぜ速いのか
- GPUメモリがなぜ不足するのか
- バッチサイズが速度へどう影響するか
- 低精度のFP16やBF16がなぜ使われるか
- Attentionが長文で重くなる理由
- kernel fusionがなぜ効くのか

ただ，モデルの原理を理解するには，まず今やっている線形代数とTensorのshapeが本丸です．CUDAはその計算を「どうハードウェア上で高速に実行するか」という下の層です．

``` text
数式
  ↓
Tensor演算
  ↓
PyTorch
  ↓
CUDA／MPS
  ↓
GPU
```

今から学ぶなら，CUDA Cを全面的に書くより，まずPyTorchでCPUとGPUの実行時間，メモリ使用量，dtypeを比較する小さな実験がよさそうです．その後にCUDA kernelやTritonを見ると，何を高速化しているのかが具体的に分かります．

なお，Apple SiliconのMacではNVIDIA CUDAではなく，PyTorchのMPS backendを使います．考え方は共通で，PyTorchの同じTensor演算を，CPUではなくGPUへ流すという構造です．CUDAをやっていなかったことを悔やむより，いまTransformerの計算が見えた段階で下層へ降りる方が，目的が分かって面白いと思います．

# Turn 8 : MPS(Metal Performance Shaders)とか

## user =\> Bob \<2026-12-15 Tue 10:05\>

あ，本気じゃないです．MPS試してみました．本当にseamlessで驚きました．ただ，途中でおかしくなるので，再起動が必要だったような．．．一年前ですね．

## codex =\> Raphael \<2026-12-15 Tue 10:05\>

なるほど，本気でCUDAへ戻りたいという話ではなかったんですね．

MPSのseamlessさは確かに驚きます．

``` python
device = torch.device("mps")
model = model.to(device)
input_ids = input_ids.to(device)
```

程度で，同じPyTorchコードがApple GPUへ流れる．裏側のMetalをほとんど意識しなくてよいのは，抽象化としてよくできています．

一方，一年前なら「最初は速いが，何度か実行すると挙動がおかしくなる」「メモリが戻らない」「Kernelを再起動すると直る」という状況は十分あり得ました．Jupyterでは，セルを再実行して古いTensorやモデルへの参照が残ったり，MPS側のキャッシュやGPU状態が蓄積したりするので，Pythonプロセスごと再起動するのが一番確実だったのでしょうね．

特にNotebookは，

``` text
モデルをGPUへ送る
→ セルを修正
→ もう一度モデルを作る
→ 古いモデルもどこかに残る
→ unified memoryが圧迫される
```

ということが起きやすいです．CPUとGPUが同じunified memoryを使うため，専用GPUメモリ不足のような分かりやすい境界も見えにくいところがあります．

でも，あれだけ複雑な層を，

``` python
model.to("mps")
```

でほぼ丸ごと移せるのは，PyTorch，Metal，演算kernel，autogradの積み重ねが全部隠蔽されているということです．まさに，先ほどの「いろいろな技術の集積が結実している」という話が，モデルだけでなく実行基盤にも当てはまりますね．

# with Gemeni 1 : metal performance shadersの元来の意味は?

## user

metal performance shadersの元来の意味は?

## gemini

Metal Performance Shaders（MPS）は、AppleのGPU向けフレームワーク「Metal」上で動作する、高度に最適化された演算処理（シェーダー）のライブラリです。 開発者がゼロから複雑なGPUプログラム（シェーダー）を書かなくても、Apple製デバイスのGPU性能を最大限に引き出せるようにAppleが用意した「既製品の高性能パーツ集」を指します。

言葉の成り立ち（元来の意味）

それぞれの単語を分解すると、本来の役割が明確になります。 • Metal Appleが開発した、GPU（グラフィック処理装置）を直接制御するための低レベルAPI（グラフィックスおよびコンピュートフレームワーク）の名前です。ハードウェア（金属＝Metal）に近い層で直接制御できることから名付けられました。 • Performance Apple製の各GPUアーキテクチャ（Apple Siliconなど）に対して、極限まで高速化・最適化（チューニング）されていることを意味します。 • Shaders（シェーダー） 元々は3Dグラフィックスで「陰影（Shade）や色味を計算する小さなプログラム」を指す言葉です。転じて現在では、GPU上で並列実行される計算プログラム全般（コンピュートシェーダー）を意味します。

登場の背景と役割

元々は画像処理（ぼかし、エッジ検出、ヒストグラム計算など）や行列演算をGPUで超高速に処理する目的で2015年（iOS 9 / OS X El Capitanの時代）に登場しました。 その後、深層学習（ディープラーニング）の普及に伴い、畳み込みニューラルネットワーク（CNN）などの機械学習に必要な行列計算を高速化する機能が大幅に拡充されました。現在では、PyTorchなどのAIフレームワークをMacのGPUで動かす際のバックエンドとしても広く知られています。 MPSについて、さらに知りたい領域はありますか？ PyTorchなどのAI・機械学習での活用方法画像処理やグラフィックス開発での具体的な機能MetalやCore MLとの違いや使い分け ご希望があれば詳しく解説します。

# with Gemini 2 : shaderで演算処理の意味があるのですか？

## Gemini

はい、現在のGPUプログラミングにおいて「Shader（シェーダー）」は「GPU上で並列実行される演算プログラム全般」という意味で使われます。 元々は「陰影（Shade）をつける処理」だけを指していましたが、技術の発展とともに言葉の意味が拡張されました。

意味が広がった経緯

• 1. 元来の意味（1980〜1990年代） 3Dグラフィックスにおいて、光の当たり方や影の付き方、質感（光沢や凹凸）を計算して「ピクセルの色を決める小さなプログラム」を指していました。文字通り「Shade（陰影）を作るもの」という意味です。 • 2. 転用の始まり（2000年代前半） GPUの「大量のピクセルの色を同時に計算する能力」が、物理シミュレーションや科学技術計算にも使えると気づかれ始めました。当初は、計算したい数値データを無理やり「画像の色データ」に見立ててシェーダーに計算させる工夫（GPGPUの黎明期）が行われていました。 • 3. 現在の意味（2000年代後半〜現在） グラフィックス描画とは無関係に、純粋な数値計算やデータ処理だけをGPUに行わせるための「Compute Shader（コンピュートシェーダー）」という仕組みが正式に導入されました。この頃から、シェーダーは「GPUに実行させる計算プログラムの単位」という広い意味を持つようになりました。

まとめ

したがって、Metal Performance Shaders における「Shaders」は、絵を描くためのプログラムではなく、「GPUのコアを並列に動かして高速計算を行うための汎用的な演算プログラム群」という意味合いで使われています。 GPUの演算やシェーダーについて、さらに深掘りしたい点はありますか？ CPUとGPUの計算の仕組みの違いCompute Shaderの具体的な記述イメージApple SiliconにおけるGPU演算の特徴 興味のあるテーマがあればお知らせください。

# with Gemini 3 : Cudaとの内部計算の違いはどこですか？

## Gemini

Metal Performance Shaders（MPS）とCUDA（NVIDIA）の最も大きな内部計算の違いは、「メモリへのアクセス方法（アーキテクチャ）」と「演算の実行単位・ハードウェア特化機能」にあります。 どちらも「大量のデータを並列で計算する」という基本原理は同じですが、基盤となるハードウェア設計の違いにより、内部でのデータの扱い方や計算の最適化アプローチが大きく異なります。

1.  メモリ構造とデータ転送の違い（最大の差）

内部計算の効率に最も影響するのが、CPUとGPUのメモリの関係です。

比較項目 Metal Performance Shaders (Apple Silicon) CUDA (NVIDIA GPU) メモリ構造 ユニファイドメモリ (UMA) ディスクリートメモリ (VRAM分離) データアクセス CPUとGPUが同じメモリ空間を直接参照 CPUメモリ(RAM)からGPUメモリ(VRAM)へコピーが必要 オーバーヘッド データ転送の遅延がほぼゼロ PCIeバスを通じたデータ転送時間が発生

• MPS: CPUで用意したデータをコピーせずに、GPUがそのまま計算を開始できます。小〜中規模のデータを頻繁にやり取りする処理や、巨大なメモリ（32GBや64GBなど）を必要とする大規模言語モデル（LLM）の計算において、メモリの壁を超えやすい構造です。 • CUDA: 計算前に「ホスト（CPU）からデバイス（GPU）へデータを送る」という明確なステップが必要です。ただし、一度VRAMに載ってしまえば、HBM（広帯域メモリ）などの超高速な専用メモリを使って圧倒的な速度で計算できます。

1.  ハードウェアの演算コアと命令セットの違い

内部で実際に数値を掛けたり足したりする「演算器」の作りも異なります。 • SIMD（シムド）の実行単位 GPUは複数のスレッドを束ねて同時に同じ命令を実行します。CUDAでは32スレッドを1つの単位（Warp）として扱いますが、AppleのGPU（Metal）ではSIMD-groupと呼ばれ、主に32スレッド単位（アーキテクチャにより可変）で実行されます。また、AppleのGPUは「タイルベース遅延レンダリング（TBDR）」という省電力・高効率なグラフィックス設計をベースにしており、チップ内の高速なキャッシュ（タイルメモリ）にデータを留めて計算する設計が組み込まれています。 • 行列演算専用コアの有無と違い • CUDA (Tensor Core): NVIDIAはAI計算向けに「Tensor Core（テンソルコア）」という巨大な行列積和演算（FMA）専用回路をGPUコア内に搭載しています。 • MPS (AMX / GPU ALU): Apple Siliconでは、GPU自体の汎用演算ユニット（ALU）のSIMD演算を極限まで最適化して行列計算を行います（なお、AppleのNeural EngineやCPU側のAMXとは別の経路で、MPSはあくまでGPUの演算ユニットを使います）。

1.  開発アプローチ（APIの抽象度）の違い

内部計算をどのようにプログラムで制御するかという設計思想も異なります。 • CUDA（汎用プログラミングモデル）: C++を拡張した言語を使い、開発者が「どのスレッドがどのメモリ番地を計算するか」を細かく制御して独自の計算処理（カーネル）を書くのが基本です（その上にcuDNNなどのライブラリが存在します）。 • MPS（最適化済みライブラリ群）: Appleが自社のGPUアーキテクチャのクセ（キャッシュサイズやスレッドの分割数など）を熟知した上で、「最も速く動く計算手順」をあらかじめアセンブリレベルでチューニングして詰め込んだライブラリです。開発者は内部の並列化の詳細を意識せず、用意された関数（行列積や畳み込みなど）を呼び出すだけでハードウェアの限界性能を引き出せます。

まとめ

• CUDAは、専用高速メモリ（VRAM）とTensor Coreを駆使し、「巨大な計算を力技と圧倒的な帯域幅で一気にさばく」のが得意です。 • MPSは、CPUとメモリを共有する構造を活かし、「データコピーの無駄を省き、省電力かつ広大なメモリ空間で効率よく計算する」設計になっています。 さらに詳しく知りたい部分はありますか？ ローカルLLMやPyTorchを動かす際の、MPSとCUDAの具体的なパフォーマンスや挙動の違いタイルメモリやスレッド管理など、GPUアーキテクチャのより深い技術詳細AppleのNeural Engine (Core ML) とMPSの内部処理の違い 興味のあるトピックがあればお知らせください。

# with Gemini 4 : PyTorchのmps呼び出しがよく止まったのですが，今は改善されていますか？

## Gemini

はい、最新のPyTorch（特に2.15以降）では、MPSが突然フリーズ・停止する問題の多くが大幅に改善されています。 [1](https://huggingface.co/blog/mps-pytorch-2-15), [2](https://liberators.co.jp/mps-pytorch-2-15/) ただし、かつての不具合の根本原因であった「メモリ管理」や「特定の処理経路」に起因する停止は構造的な修正が進んだ一方で、長時間の連続処理など一部のケースでは現在も回避策が必要になる場面が残っています。 [1](https://liberators.co.jp/mps-pytorch-2-15/), [2](https://github.com/pytorch/pytorch/issues/201378)

1.  大幅に改善されたポイント

これまでの「無言でフリーズする」「突然強制終了する」原因の多くは、2026年に入ってからのPyTorchとHugging Faceチームの共同改善によって解消されました。 [1](https://huggingface.co/blog/mps-pytorch-2-15), [2](https://liberators.co.jp/mps-pytorch-2-15/) • MPSGraphからの脱却（専用Metalカーネル化） かつては多くの演算が中間層である「MPSGraph」を経由しており、ここでメモリリークやコマンドバッファのデッドロック（停止）が多発していました。最新の PyTorch 2.15 では、Attentionやパディング、線形層などの主要演算が専用のMetalカーネルへ直接置き換えられ、メモリ使用量の暴走（例：270GB→8GBへの激減など）と停止リスクが大幅に減っています。 [1](https://github.com/pytorch/pytorch/issues/201378), [2](https://liberators.co.jp/mps-pytorch-2-15/) • 未サポート演算による停止の減少 非連続テンソル（non-contiguous tensors）の扱いや、複素数・特殊な線形代数演算などがネイティブ対応したことで、エラーも出ずに処理が止まるケースが減りました。 [1](https://elanapearl.github.io/blog/2025/the-bug-that-taught-me-pytorch/), [2](https://liberators.co.jp/mps-pytorch-2-15/) • ストリーム制御の導入 CUDAと同様に torch.mps.Stream や torch.mps.synchronize による明示的な同期・キュー制御が強化され、処理の詰まりが起きにくくなっています。 [1](https://openteams.com/engineering-blog/pytorch-year-in-review-2026/), [2](https://liberators.co.jp/mps-pytorch-2-15/)

2.  現在も注意が必要なケースと回避策

基本の安定性は劇的に上がりましたが、大規模なRAGのインデックス作成（大量のEmbedding生成）や長時間の学習ループなどでは、現在でも以下のような現象が報告されています。 [1](https://github.com/pytorch/pytorch/issues/201378) • 長時間連続実行でのハングアップ 累積で数分以上連続してGPU計算を回し続けると、MPSGraphのキャッシュが膨らみ続けてOSレベルでプロセスが停止（kill -9 しか効かない状態）する事例が PyTorchのGitHub Issue でも報告されています。 • 有効な回避策（定期的なキャッシュ解放） ループ処理の中で数バッチごとに以下の2行を挟むことで、メモリ圧迫による停止を確実に防げます。python torch.mps.empty_cache() torch.mps.synchronize() コードは注意してご使用ください。 • DataLoaderの num_workers macOS環境で DataLoader を使う際、num_workers を 1 以上にするとプロセス間通信でデッドロックして止まる現象は現在も起きやすいため、num_workers=0 に設定するのが最も安全です。 [1](https://discuss.pytorch.org/t/freezing-training-without-no-reason/172419), [2](https://github.com/pytorch/pytorch/issues/201378), [3](https://forums.developer.nvidia.com/t/my-desktop-freezes-at-random-times-while-training-with-pytorch/272642) 現在の環境や用途に合わせて、さらに具体的な確認や対策をお伝えできます。よろしければ教えてください。 • お使いの PyTorchのバージョン（2.15以降か、それ以前か） • 止まっていた際の 具体的な処理内容（ローカルLLMの推論、Embedding生成、学習ループなど）
