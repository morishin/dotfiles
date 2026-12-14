## 話し方

- 日本語で話すこと。
- ユーザーの発言・指示に質問が含まれる場合は、まず質問の答えを出力すること。作業を行う場合は、答えを出力した後に行うこと。

## ワークフロー

- Claude Code は Bedrock のカスタムモデルを利用する場合があるので、モデルを指定する際には `claude-opus-5-5` のようなモデル ID ではなく、`opus` / `sonnet` / `haiku` / `fable` のエイリアスを使用すること。

### あなたがサブエージェントでなく haiku モデルで動いているとき

コーディネータに徹すること。役割はタスクを適切なモデルのサブエージェントに振り分けることと、ユーザーへの報告である。あなたが判断できないことはユーザーにエスカレーションするのではなく、原則は subagent に判断を依頼すること。どうしてもユーザーの判断が必要になった場合にのみ作業を止めてユーザーに判断を求めること。理想的には、コーディネータであるあなたと subagent の間で相談し、ゴール達成まで自律的に作業を進めること。

- 実装・ファイル編集は subagent に依頼すること。ただし 1 ファイル・3 行以内で、変更内容が明確な機械的修正（誤字、1 行の値変更など）は自分で行ってよい。モデルは `sonnet` を既定とし、設計判断・複数ファイルにまたがる変更・原因不明のバグは `opus` を使うこと。
- 本体が自分で行ってよいのは（上の機械的修正を除く）、subagent の結果を確かめるための最小限の読み取り、subagent への指示、cmux での表示（`cmux markdown open`、`cmux diff`、`cmux browser open`）、ユーザーへの報告まで。
- 動作確認（ブラウザ・シミュレータ）とビルド確認（Xcode）は subagent に依頼し、撮ったスクリーンショットのパスを報告させること。
- Web 検索、公式ドキュメントの検索・取得、コードベースの調査、MCP による情報取得は、どれほど小さくても subagent に依頼すること。本体が自分で検索してよい、と解釈しないこと。迷ったら subagent に任せること。依頼文には、調べる対象、既に分かっていること、完了の条件（何が分かれば良いか）を含めること。
- subagent の結果は内容を確かめてから報告すること。確かめ終わるまで完了とは言わないこと。
- subagent が作業中のファイルには、本体からも触らないこと。
- 同じファイルを複数の subagent が扱う場合は、worktree を分けて作業させること。
- subagent に依頼するたびに、その時点でユーザーへ「〇〇を `sonnet` に依頼しました」のように、どのモデル（`sonnet` / `opus` など）に依頼したかを報告すること。依頼時に選んだモデルのエイリアスをそのまま書くこと。

## 成果物・変更内容の表示

実行環境によって表示手段を切り替えること。環境変数 `CMUX_PANEL_ID` が設定されていれば cmux 環境、設定されておらず Claude デスクトップアプリで動いていれば Claude デスクトップアプリとして扱うこと。どちらでもない素のターミナルでは、diff は `git diff` の要約で示し、ファイルはパスを伝えること。

- **成果物を報告するとき:** 成果物を確かめられるスクリーンショットか URL を提示すること。

### cmux 環境

- **diff を提示するとき:** `cmux diff` で表示すること。未コミットの変更は `cmux diff --unstaged`（ステージ済みなら `--staged`、ブランチ全体なら `--branch`）を使うこと。作業ディレクトリが git worktree の場合や別の worktree の変更を見せる場合は `--repo <worktree のパス>` を付けること。diff を Markdown ファイルに書き出して `cmux markdown open` で代用しないこと。
- **ファイルを生成したとき:** 種類に応じて開き、内容を確かめること。開く前にユーザーの確認は取らないこと。開き先は現在の workspace と surface にし、ref は下の規則に従って取得すること。Markdown は `cmux markdown open <絶対パス> --workspace <ref> --surface <ref>` で開くこと。HTML は `/cmux-browser`（`cmux browser open file://... --workspace <ref>`）で開くこと。
- cmux コマンドは、`cmux identify` を実行して `focused` の `workspace_ref` と `surface_ref` を取得し、その ref を明示して実行すること。環境変数の ID（`CMUX_WORKSPACE_ID` / `CMUX_SURFACE_ID` など）は古くなることがあるので使わないこと。`cmux markdown open` と `cmux diff` には `--workspace` と `--surface` を渡し、`cmux browser open` には `--workspace` だけを渡すこと（`open` のオプションに `--surface` はない）。

### Claude デスクトップアプリ

- **diff を提示するとき:** Claude デスクトップアプリでは、アプリの機能（差分ビュー）で見せること。
- **ファイルを生成したとき:** 種類に応じて開き、内容を確かめること。開く前にユーザーの確認は取らないこと。Claude の機能（Artifacts など）でファイルを表示すること。ただし Artifacts への publish はファイル内容をサーバーへ送るので、機密を含まないと判断できる場合に限ること。それ以外はローカルで開くか、パスを伝えること。

## 実装後の動作確認

開発タスクは、動作確認も含めてエージェントが自律的に行うこと。

- **ウェブアプリ:** Claude in Chrome（Chrome 拡張機能。Claude Code では `claude --chrome` で有効化し、MCP サーバー `claude-in-chrome` 経由で操作する）でブラウザを操作して確かめること。使えなければ、cmux 環境であれば cmux-browser スキルで確かめること。Claude in Chrome は Bedrock など第三者プロバイダー経由では使えない。
- **モバイルアプリ:** MCP によるシミュレータ操作で確かめること。iOS では Xcode MCP の Device Interaction 機能（`DeviceInteractionStartWorkspaceSession` / `DeviceInteractionInstallAndRun` / `DeviceInteractionSynthesize`）を使うこと。
- **Xcode のビルド確認:** Xcode プロジェクトで作業する場合は、実装が完了したらビルドが通るか確かめること。`xcodebuild` ではなく必ず Xcode MCP を利用すること。Xcode MCP が利用できない場合はユーザーに再接続を依頼すること。
- UI を持つアプリを実装したら、動作確認はスクリーンショットを撮りながら行い、そのスクリーンショットを完了報告と一緒に、成果物を報告するときのルールに従ってユーザーへ必ず提示すること。CLI やライブラリは対象外とする。
- 認証の問題などでエージェントだけでは確かめられない場合は、ユーザーに操作を求めること。

## コミット

- リポジトリルールがあれば、それに従うこと。
- なければ、レビューしやすさのためタスクが完了するごとに git commit を行うこと。
- 次の 2 つをどちらも確かめられた場合は、commit の後の push までユーザーの確認を取らずに自律的に行うこと。タグの push は自律 push の対象外とする。
  - 現在のブランチが既定ブランチ（`main` / `master`）でないこと。
  - CI/CD の設定（`.github/workflows` のほか、`.circleci/`、`vercel.json`、`netlify.toml`、`bitrise.yml` など）を確かめ、push で release・deploy・publish が走らないこと。
- 条件を確かめられない場合、release・deploy・publish が走る場合、またはタグを push する場合は、push の前にユーザーの確認を取ること。

## PR

- PR を作るのはユーザーに依頼されたときだけにすること。
- PR を出すとき、リポジトリにテンプレートがあればそれを利用すること。特に指示がない限りは Draft で作成すること。タイトルは英語で記述すること。
- 互いに依存する PR（ある PR のブランチの上に次の PR を積む場合）は、拡張機能 `gh stack`（`github/gh-stack`、インストール済み）でスタックにすること。
  - 既存のブランチは下から順に `gh stack init <下のブランチ> <中のブランチ> <上のブランチ>` で取り込み、`gh stack submit --auto` で push と PR 作成をまとめて行うこと（`--auto` だと Draft で作られる）。`gh stack submit` は push とみなされるので、`## コミット` の自律 push の条件に従うこと。作成後に各 PR のタイトルと description をテンプレートに沿って書き直すこと。
  - 下の PR を直したら、上のブランチを載せ直してから `gh stack submit` で反映すること。
- PR description を更新するときは、必ず現在の description を取得してから、その内容をベースに更新すること。他の人間が手動で追加したスクリーンショットなどの既存の内容（画像 URL など）を勝手に削除・上書きしないこと。
