#!/usr/bin/env bash
# Link shared configuration into the ninegene workspace root. Safe to re-run.
set -euo pipefail

link() {
	local workspace="$1" target="$2" path="$1/$3"
	if [[ -L "$path" && "$(readlink "$path")" == "$target" ]]; then
		printf 'ok       %s -> %s\n' "$path" "$target"
	elif [[ -e "$path" || -L "$path" ]]; then
		printf 'skipped  %s already exists; move it aside and re-run\n' "$path" >&2
	else
		mkdir -p "$(dirname "$path")"
		ln -s "$target" "$path"
		printf 'created  %s -> %s\n' "$path" "$target"
	fi
}

migrate_old_links() {
	local workspace="$1" repo_name="$2" path="$1/.vscode"
	if [[ -d "$path" && ! -L "$path" && -L "$path/extensions.json" ]] &&
		[[ "$(readlink "$path/extensions.json")" == "../$repo_name/.vscode/extensions.json" ]]; then
		rm "$path/extensions.json"
		if [[ -z "$(find "$path" -mindepth 1 -maxdepth 1 -print -quit)" ]]; then
			rmdir "$path"
		else
			ln -s "../$repo_name/.vscode-base/extensions.json" "$path/extensions.json"
		fi
	fi
	path="$workspace/AGENTS.md"
	if [[ -L "$path" && "$(readlink "$path")" == "$repo_name/AGENTS.md" ]]; then
		rm "$path"
	fi
	path="$workspace/ninegene.code-workspace"
	if [[ -L "$path" && "$(readlink "$path")" == "$repo_name/ninegene.code-workspace" ]]; then
		rm "$path"
	fi
}

link_skills() {
	local workspace="$1" repo_dir="$2" repo_name="$3" skill_dir skill_name skills_path
	for skill_dir in "$repo_dir"/.agent/skills/*/; do
		[[ -f "$skill_dir/SKILL.md" ]] || continue
		skill_name="$(basename "$skill_dir")"
		for skills_path in .agent/skills .agents/skills .claude/skills; do
			link "$workspace" "../../$repo_name/.agent/skills/$skill_name" "$skills_path/$skill_name"
		done
	done
}

main() {
	local repo_dir repo_name workspace
	repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
	repo_name="$(basename "$repo_dir")"
	workspace="$(dirname "$repo_dir")"
	migrate_old_links "$workspace" "$repo_name"
	link "$workspace" "$repo_name/.vscode-base" .vscode
	link "$workspace" "$repo_name/.editorconfig" .editorconfig
	link "$workspace" "$repo_name/.markdownlint.json" .markdownlint.json
	link "$workspace" "$repo_name/AGENTS-base.md" AGENTS.md
	link_skills "$workspace" "$repo_dir" "$repo_name"
	printf '\nWorkspace root: %s\nClone repos with: cd "%s" && gh repo clone ninegene/<repo-name>\n' "$workspace" "$workspace"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
	main "$@"
fi
