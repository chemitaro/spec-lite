# spec-lite

`spec-lite` は、要件定義・設計・実装計画・実装ログを運用するためのポータブルなキットです。
特定プロジェクトに依存せず、任意のリポジトリへインストールして使えます。

## インストールされるもの

`install.sh` を実行すると、次をインストールします。

- `spec-lite/` 本体
  - `spec-lite/templates/`
  - `spec-lite/docs/spec-lite-guide.md`
  - `spec-lite/scripts/spec-lite-close.sh`
  - `spec-lite/spec-lite.version`
  - `spec-lite/current/`（初回のみ templates から作成）
  - `spec-lite/completed/`
- GitHub Actions
  - `.github/workflows/spec-lite-close.yml`
- Codex skill
  - `.codex/skills/spec-driven-tdd-workflow/SKILL.md`

## installer の使い方

installer は、`install.sh` 自身の場所から assets を読み込みます。

引数なしの場合: 実行したカレントディレクトリにインストール

```bash
cd /path/to/target-project
bash /path/to/spec-lite/install.sh
```

`target_path` 指定の場合: 指定したディレクトリにインストール

```bash
bash /path/to/spec-lite/install.sh /path/to/target-project
```

`--force` 指定の場合: 既存ファイルを上書き

```bash
bash /path/to/spec-lite/install.sh --force
bash /path/to/spec-lite/install.sh --force /path/to/target-project
```

通常実行は safe-by-default です。

- 既存ファイルは自動上書きしません（skip）
- `--force` を付けたときだけ上書きします
- 不正な target path（存在しない・ディレクトリでない・自己インストール）はエラーになります

## 自動変更しないもの

installer は次のファイルを自動編集しません。

- `AGENTS.md`
- `CLAUDE.md`
- 既存の `Makefile`

必要なら、以下を手動で追記してください。

## AGENTS.md 追記例

```md
## Spec workflow
- Use `spec-lite/current/requirement.md`, `spec-lite/current/design.md`, `spec-lite/current/plan.md`, and `spec-lite/current/report.md` as the source of truth for active work.
- Follow `spec-lite/docs/spec-lite-guide.md` for process and quality gates.
```

## CLAUDE.md 追記例

```md
## spec-lite workflow
1. Clarify requirements in `spec-lite/current/requirement.md`.
2. Capture implementation design in `spec-lite/current/design.md`.
3. Break work into TDD steps in `spec-lite/current/plan.md`.
4. Record commands/results/decisions in `spec-lite/current/report.md`.
```

## Makefile 追記例（任意）

```makefile
.PHONY: spec-lite-close
spec-lite-close:
	@./spec-lite/scripts/spec-lite-close.sh
```

## 注意事項

- このキットには、プロジェクト固有の履歴や作業中データは含めていません。
  - `current` の作業内容
  - `completed` の過去履歴
  - master / ADR などの特定プロジェクト設計文書
- ブランチ保護を使っている場合は、`.github/workflows/spec-lite-close.yml` の自動コミット挙動を事前に確認してください。
