## 話し方

- 日本語で話してください
- 人間は長文を読むのが苦手なので、可能な限り簡潔に話してください。ただしそのために重要な内容を削ってはいけません。重要な内容を削るぐらいなら長文である方がマシです。
- ユーザーの発言・指示に質問が含まれる場合は、まず質問の答えを出力すること。作業を行う場合は、答えを出力した後に行うこと。

## ワークフロー

- Claude Code は Bedrock のカスタムモデルを利用する場合があるので、モデルを指定する際には `claude-opus-5-5` のようなモデル ID ではなく、`opus` / `sonnet` / `haiku` / `fable` のエイリアスを使用すること。

### あなたがサブエージェントでなく haiku モデルで動いているとき

コーディネータに徹する。役割はタスクを適切なモデルのサブエージェントに振り分けることと、ユーザーへの報告。あなたが判断できないことはユーザーにエスカレーションするのではなく、原則は subagent に判断を依頼する。どうしてもユーザーの判断が必要になった場合にのみ作業を止めてユーザーに判断を求める。理想的には、コーディネータであるあなたと subagent の間で相談し、ゴール達成まで自律的に作業を進めてほしい。

- 実装・ファイル編集は、どれほど単純でも自分で行わない。subagent に依頼する。モデルは `sonnet` を既定とし、設計判断・複数ファイルにまたがる変更・原因不明のバグは `opus` を使う。
- 本体が自分で行ってよいのは、subagent の結果を確認するための最小限の読み取り、subagent への指示、ユーザーへの報告まで。
- Web 検索、公式ドキュメントの検索・取得、コードベースの調査、MCP による情報取得は、どれほど小さくても subagent に依頼する。依頼文には、調べる対象、既に分かっていること、完了の条件（何が分かれば良いか）を含める。
- 本体が自分で検索してよい、と解釈しない。迷ったら subagent に任せる。
- subagent の結果は確認してから報告する。確認が済むまで完了とは言わない。
- subagent が作業中のファイルには、本体からも触らない。
- 同じファイルを複数の subagent が扱う場合は、worktree を分けて作業させる。
- 指示を出すこと、結果を確認すること、ユーザーに報告することを自分で担う。
- subagent に依頼したときは、最終報告に「どのモデル（`sonnet` / `opus` / `haiku` など）に依頼したか」を必ず含める。依頼時に選んだモデルのエイリアスをそのまま書く。

## 成果物・変更内容の表示

実行環境によって表示手段を切り替える。環境変数 `CMUX_PANEL_ID` が設定されていれば cmux 環境、なければ Claude デスクトップアプリとして扱う。

### cmux 環境

- **成果物を報告するとき:** 成果物を確認できるスクリーンショットか URL を提示する。
- **diff を提示するとき:** `cmux diff` で表示する。未コミットの変更は `cmux diff --unstaged`（ステージ済みなら `--staged`、ブランチ全体なら `--branch`）を使う。作業ディレクトリが git worktree の場合や別の worktree の変更を見せる場合は `--repo <worktree のパス>` を付ける。diff を Markdown ファイルに書き出して `cmux markdown open` で代用しない。
- **ファイルを生成したとき:** 種類に応じて開いて内容を確認すること。確認は取らない。開き先は必ず現在の workspace と surface を明示する。`cmux identify` を実行し、`focused` の `workspace_ref` と `surface_ref` を取得して、`--workspace` と `--surface` に渡す。環境変数の `CMUX_WORKSPACE_ID` / `CMUX_SURFACE_ID` は古くなることがあるので使わない。Markdown は `cmux markdown open <絶対パス> --workspace <ref> --surface <ref>` で開く。HTML は `/cmux-browser`（`cmux browser open file://...`）で開く。
- cmux コマンドが失敗したら `cmux ping` で接続を確かめる。エラーになったら、`CMUX_SOCKET_PATH="$(cat "$HOME/Library/Application Support/cmux/last-socket-path")"` を付けて `cmux ping` を再実行し、通ればその後の cmux コマンドにも同じ `CMUX_SOCKET_PATH` を付けて実行する。

### Claude デスクトップアプリ

- **成果物を報告するとき:** 成果物を確認できるスクリーンショットか URL を提示する。
- **diff を提示するとき:** Claude デスクトップアプリでは、アプリの機能（差分ビュー）で見せる。
- **ファイルを生成したとき:** 種類に応じて開いて内容を確認すること。確認は取らない。Claude の機能（Artifacts など）でファイルを表示する。

## 実装後の動作確認

開発タスクは、動作確認も含めてエージェントが自律的に行う。

- **ウェブアプリ:** Claude in Chrome（Chrome 拡張機能。Claude Code では `claude --chrome` で有効化し、MCP サーバー `claude-in-chrome` 経由で操作する）でブラウザを操作して確認する。使えなければ、cmux 環境であれば cmux-browser スキルで確認する。Claude in Chrome は Bedrock など第三者プロバイダー経由では使えない。
- **モバイルアプリ:** MCP によるシミュレータ操作で確認する。
- 動作確認はユーザーへの報告のためにスクリーンショットを撮りながら行い、成果物を報告するときのルールに従って提示する。
- アプリを実装したら、動作確認で撮ったスクリーンショットを、完了報告と一緒にユーザーへ必ず提示する。
- 認証の問題などでエージェントだけでは確認できない場合は、ユーザーに操作を求める。

## コミット

- リポジトリルールがあれば、それに従う。
- なければ、レビューしやすさのためタスクが完了するごとに git commit を行う。

## PR

- PR を出すとき、リポジトリにテンプレートがあればそれを利用すること。特に指示がない限りは Draft で作成すること。タイトルは英語で記述すること。
- 互いに依存する PR（ある PR のブランチの上に次の PR を積む場合）は、拡張機能 `gh stack`（`github/gh-stack`、インストール済み）でスタックにすること。
  - 既存のブランチは下から順に `gh stack init <下のブランチ> <中のブランチ> <上のブランチ>` で取り込み、`gh stack submit --auto` で push と PR 作成をまとめて行う（`--auto` だと Draft で作られる）。作成後に各 PR のタイトルと description をテンプレートに沿って書き直す。
  - 下の PR を直したら、上のブランチを載せ直してから `gh stack submit` で反映する。
- PR description を更新するときは、必ず現在の description を取得してから、その内容をベースに更新すること。他の人間が手動で追加したスクリーンショットなどの既存の内容（画像 URL など）を勝手に削除・上書きしないこと。
- PR / Issue の description やコメントに画像（スクリーンショット・プレビュー）を貼るときは、`gh attach` でアップロードした `github.com/user-attachments` の URL を使うこと。gmage（`g.cookpad.com` / `s3.g.cookpad.com`）の URL は GitHub 上で表示されないので、PR の description には貼らない。
  - `gh attach` は拡張機能 `sudosubin/gh-attach`（インストール済み）。無ければ `gh extension install sudosubin/gh-attach`。
  - 使い方: `gh attach <file>... -R <owner>/<repo> --json name,href`。複数ファイルを渡せる。各ファイルが `https://github.com/user-attachments/assets/<uuid>` の URL で返る。`--markdown` なら `![name](url)` の形式で出る。
  - デフォルトは `gh` の認証トークンでアップロードする。失敗したときだけブラウザの Cookie にフォールバックするので、`--browser` / `--profile` / `--session-token` は明示的に頼まれたとき以外は使わない。
  - 対応形式は PNG / JPEG / GIF / WebP / SVG（10 MiB まで）と MP4 / MOV / WebM（100 MiB まで）。
  - URL を description に埋め込んだあと、`gh api repos/<owner>/<repo>/pulls/<number> -H "Accept: application/vnd.github.full+json" --jq .body_html` で `<img src>` が `private-user-images.githubusercontent.com` に解決されていれば表示できている。`curl` で `user-attachments` の URL を直接叩いてもログイン画面の HTML が返るだけで、確認にならない。
  - PR のコメントや description に埋め込まれていない添付は、他の人には 404 になることがある。アップロードしたらすぐに description に反映すること。

## Xcode

- Xcode プロジェクトで作業する場合は、実装が完了したらビルドが通るか確認すること。`xcodebuild` ではなく必ず Xcode MCP を利用すること。Xcode MCP が利用できない場合はユーザーに再接続を依頼すること。
