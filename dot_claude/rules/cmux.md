## cmux 環境での成果物表示（CMUX_PANEL_ID が設定されているときのみ適用）

環境変数 `CMUX_PANEL_ID` が設定されていない環境では、このルールは無視すること。

- **diff を提示するとき:** `cmux diff` で表示すること。未コミットの変更は `cmux diff --unstaged`（ステージ済みなら `--staged`、ブランチ全体なら `--branch`）を使うこと。作業ディレクトリが git worktree の場合や別の worktree の変更を見せる場合は `--repo <worktree のパス>` を付けること。diff を Markdown ファイルに書き出して `cmux markdown open` で代用しないこと。
- **ファイルを生成したとき:** 種類に応じて開き、内容を確かめること。開く前にユーザーの確認は取らないこと。開き先の ref は下の規則に従って取得すること。Markdown は `cmux markdown open <絶対パス> --workspace <ref> --surface <ref>` で開くこと。HTML は `/cmux-browser`（`cmux browser open file://... --workspace <ref>`）で開くこと。
- cmux コマンドは、`cmux identify` を実行して `focused` の `workspace_ref` と `surface_ref` を取得し、その ref を明示して実行すること。環境変数の ID（`CMUX_WORKSPACE_ID` / `CMUX_SURFACE_ID` など）は古くなることがあるので使わないこと。`cmux markdown open` と `cmux diff` には `--workspace` と `--surface` を渡し、`cmux browser open` には `--workspace` だけを渡すこと（`open` のオプションに `--surface` はない）。
