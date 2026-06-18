#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/autoscan-kit-tests.XXXXXX")"

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

assert_exists() {
  [[ -e "$1" ]] || fail "expected $1 to exist"
}

assert_not_exists() {
  [[ ! -e "$1" ]] || fail "expected $1 not to exist"
}

assert_contains() {
  local file="$1" text="$2"
  grep -Fq "$text" "$file" || fail "expected $file to contain: $text"
}

assert_not_contains() {
  local file="$1" text="$2"
  if grep -Fq "$text" "$file"; then
    fail "expected $file not to contain: $text"
  fi
}

copy_fixture_repo() {
  local dest="$1"
  mkdir -p "$dest/scripts" "$dest/repo-template" "$dest/git-template"
  cp "$ROOT/README.md" "$dest/README.md"
  cp -R "$ROOT/scripts/." "$dest/scripts/"
  cp -R "$ROOT/repo-template/." "$dest/repo-template/"
  cp -R "$ROOT/git-template/." "$dest/git-template/"
}

write_fake_osv_scanner() {
  local bin_dir="$1" log_file="$2"
  mkdir -p "$bin_dir"
  cat >"$bin_dir/osv-scanner" <<'SH'
#!/usr/bin/env bash
for arg in "$@"; do
  printf '<%s>' "$arg"
done >>"$OSV_LOG"
printf '\n' >>"$OSV_LOG"
SH
  chmod +x "$bin_dir/osv-scanner"
  : >"$log_file"
}

test_pre_commit_config_scans_each_filename_separately() {
  local work="$TMP_ROOT/pre-commit-config"
  local bin_dir="$work/bin"
  local log="$work/osv.log"
  mkdir -p "$work"
  write_fake_osv_scanner "$bin_dir" "$log"

  local entry
  entry="$(sed -n 's/^        entry: //p' "$ROOT/repo-template/.pre-commit-config.yaml")"

  PATH="$bin_dir:$PATH" OSV_LOG="$log" eval "$entry package-lock.json requirements.txt"

  local expected="$work/expected.log"
  cat >"$expected" <<'EOF'
<scan><-L><package-lock.json>
<scan><-L><requirements.txt>
EOF
  diff -u "$expected" "$log"
}

test_git_template_hook_uses_osv_v2_lockfile_invocation() {
  local work="$TMP_ROOT/git-template-hook"
  local bin_dir="$work/bin"
  local log="$work/osv.log"
  local repo="$work/repo"
  mkdir -p "$bin_dir" "$repo"

  # Fake osv-scanner that records the invocation form, with the scanned
  # path reduced to its basename (the hook scans a temp copy).
  cat >"$bin_dir/osv-scanner" <<'SH'
#!/usr/bin/env bash
printf '<%s><%s><%s>\n' "$1" "$2" "$(basename "${3:-}")" >>"$OSV_LOG"
SH
  chmod +x "$bin_dir/osv-scanner"
  : >"$log"

  git init -q -b main "$repo"
  printf '{}\n' >"$repo/package-lock.json"
  printf 'requests==2.32.0\n' >"$repo/requirements.txt"
  printf 'not a lockfile\n' >"$repo/README.md"
  git -C "$repo" add package-lock.json requirements.txt README.md

  (cd "$repo" && PATH="$bin_dir:$PATH" OSV_LOG="$log" "$ROOT/git-template/hooks/pre-commit" >/dev/null)

  local expected="$work/expected.log"
  cat >"$expected" <<'EOF'
<scan><-L><package-lock.json>
<scan><-L><requirements.txt>
EOF
  diff -u "$expected" "$log"
}

test_git_template_hook_scans_staged_content_not_worktree() {
  local work="$TMP_ROOT/staged-content"
  local bin_dir="$work/bin"
  local log="$work/osv.log"
  local repo="$work/repo"
  mkdir -p "$bin_dir" "$repo"

  # Fake osv-scanner that records the basename and CONTENT of the scanned file.
  cat >"$bin_dir/osv-scanner" <<'SH'
#!/usr/bin/env bash
# expects: scan -L <lockfile>
printf '%s=%s\n' "$(basename "$3")" "$(cat "$3")" >>"$OSV_LOG"
SH
  chmod +x "$bin_dir/osv-scanner"
  : >"$log"

  git init -q -b main "$repo"
  printf 'STAGED-LOCKFILE-CONTENT\n' >"$repo/package-lock.json"
  git -C "$repo" add package-lock.json
  printf 'WORKTREE-ONLY-CONTENT\n' >"$repo/package-lock.json"

  (cd "$repo" && PATH="$bin_dir:$PATH" OSV_LOG="$log" "$ROOT/git-template/hooks/pre-commit" >/dev/null)

  assert_contains "$log" "package-lock.json=STAGED-LOCKFILE-CONTENT"
  assert_not_contains "$log" "WORKTREE-ONLY-CONTENT"
}

test_hook_warns_on_manifest_without_lockfile() {
  local work="$TMP_ROOT/manifest-no-lockfile"
  local repo="$work/repo"
  local err="$work/err.log"
  mkdir -p "$repo"

  git init -q -b main "$repo"
  printf '{"dependencies": {"left-pad": "1.3.0"}}\n' >"$repo/package.json"
  git -C "$repo" add package.json

  (cd "$repo" && "$ROOT/git-template/hooks/pre-commit" >/dev/null 2>"$err")

  assert_contains "$err" "package.json"
  assert_contains "$err" "lockfile"
}

test_hook_quiet_when_manifest_has_lockfile() {
  local work="$TMP_ROOT/manifest-with-lockfile"
  local bin_dir="$work/bin"
  local log="$work/osv.log"
  local repo="$work/repo"
  local err="$work/err.log"
  mkdir -p "$repo"
  write_fake_osv_scanner "$bin_dir" "$log"

  git init -q -b main "$repo"
  printf '{"dependencies": {"left-pad": "1.3.0"}}\n' >"$repo/package.json"
  printf '{}\n' >"$repo/package-lock.json"
  git -C "$repo" add package.json package-lock.json

  (cd "$repo" && PATH="$bin_dir:$PATH" OSV_LOG="$log" \
    "$ROOT/git-template/hooks/pre-commit" >/dev/null 2>"$err")

  assert_not_contains "$err" "WARNING"
}

test_hook_warns_on_floating_version_specifiers() {
  local work="$TMP_ROOT/floating-specifiers"
  local bin_dir="$work/bin"
  local log="$work/osv.log"
  local repo="$work/repo"
  local err="$work/err.log"
  mkdir -p "$repo"
  write_fake_osv_scanner "$bin_dir" "$log"

  git init -q -b main "$repo"
  printf '{"dependencies": {"left-pad": "latest", "right-pad": "*"}}\n' >"$repo/package.json"
  printf '{}\n' >"$repo/package-lock.json"
  printf 'FROM ubuntu:latest\n' >"$repo/Dockerfile"
  git -C "$repo" add package.json package-lock.json Dockerfile

  (cd "$repo" && PATH="$bin_dir:$PATH" OSV_LOG="$log" \
    "$ROOT/git-template/hooks/pre-commit" >/dev/null 2>"$err")

  assert_contains "$err" "package.json"
  assert_contains "$err" "floating"
  assert_contains "$err" "Dockerfile"
  assert_contains "$err" ":latest"
}

test_build_dist_preserves_existing_git_dirs() {
  local fixture="$TMP_ROOT/build-dist-fixture"
  copy_fixture_repo "$fixture"

  mkdir -p "$fixture/dist/acme/autoscan-kit/.git" "$fixture/dist/acme/repo-template/.git"
  printf 'keep source git\n' >"$fixture/dist/acme/autoscan-kit/.git/marker"
  printf 'keep template git\n' >"$fixture/dist/acme/repo-template/.git/marker"
  printf 'stale\n' >"$fixture/dist/acme/autoscan-kit/stale.txt"
  printf 'stale\n' >"$fixture/dist/acme/repo-template/stale.txt"

  "$fixture/scripts/build-dist.sh" acme >/dev/null

  assert_exists "$fixture/dist/acme/autoscan-kit/.git/marker"
  assert_exists "$fixture/dist/acme/repo-template/.git/marker"
  assert_not_exists "$fixture/dist/acme/autoscan-kit/stale.txt"
  assert_not_exists "$fixture/dist/acme/repo-template/stale.txt"
  assert_exists "$fixture/dist/acme/autoscan-kit/README.md"
  assert_exists "$fixture/dist/acme/repo-template/.pre-commit-config.yaml"
}

write_fake_gh() {
  local bin_dir="$1"
  mkdir -p "$bin_dir"
  cat >"$bin_dir/gh" <<'SH'
#!/usr/bin/env bash
set -euo pipefail

log() {
  printf '%s\n' "$*" >>"$GH_LOG"
}

repo_path() {
  local repo="$1"
  printf '%s/%s.git' "$GH_REMOTE_ROOT" "${repo//\//-}"
}

case "${1:-} ${2:-}" in
  "auth status")
    log "auth status"
    exit 0
    ;;
  "repo view")
    repo="$3"
    path="$(repo_path "$repo")"
    log "repo view $repo"
    [[ -d "$path" ]] || exit 1
    printf '%s\n' "$path"
    exit 0
    ;;
  "repo create")
    repo="$3"
    path="$(repo_path "$repo")"
    log "repo create $*"
    [[ ! -e "$path" ]] || { echo "repo already exists: $repo" >&2; exit 1; }
    git init --bare -q "$path"
    exit 0
    ;;
  "api -X")
    log "api $*"
    exit 0
    ;;
esac

echo "unexpected gh invocation: $*" >&2
exit 2
SH
  chmod +x "$bin_dir/gh"
}

run_publish_with_fake_gh() {
  local fixture="$1" remote_root="$2" log="$3"
  local bin_dir="$fixture/fake-bin"
  write_fake_gh "$bin_dir"

  PATH="$bin_dir:$PATH" \
    GH_REMOTE_ROOT="$remote_root" \
    GH_LOG="$log" \
    GIT_AUTHOR_NAME="autoscan-kit tests" \
    GIT_AUTHOR_EMAIL="autoscan-kit-tests@example.invalid" \
    GIT_COMMITTER_NAME="autoscan-kit tests" \
    GIT_COMMITTER_EMAIL="autoscan-kit-tests@example.invalid" \
    SKIP_OSV=1 \
    "$fixture/scripts/publish.sh" acme --private >/dev/null
}

seed_remote_repo() {
  local bare_repo="$1" work="$2"
  git init --bare -q "$bare_repo"
  git init -q -b main "$work"
  printf 'old content\n' >"$work/old.txt"
  git -C "$work" add old.txt
  GIT_AUTHOR_NAME="autoscan-kit tests" \
    GIT_AUTHOR_EMAIL="autoscan-kit-tests@example.invalid" \
    GIT_COMMITTER_NAME="autoscan-kit tests" \
    GIT_COMMITTER_EMAIL="autoscan-kit-tests@example.invalid" \
    SKIP_OSV=1 \
    git -C "$work" commit -q -m "seed remote"
  git -C "$work" remote add origin "$bare_repo"
  git -C "$work" push -q -u origin main
}

prepare_publish_fixture() {
  local fixture="$1"
  copy_fixture_repo "$fixture"
  "$fixture/scripts/build-dist.sh" acme >/dev/null
}

test_publish_creates_missing_repos_and_pushes() {
  local fixture="$TMP_ROOT/publish-create-fixture"
  local remote_root="$TMP_ROOT/publish-create-remotes"
  local log="$TMP_ROOT/publish-create.log"
  mkdir -p "$remote_root"
  : >"$log"
  prepare_publish_fixture "$fixture"

  run_publish_with_fake_gh "$fixture" "$remote_root" "$log"

  assert_contains "$log" "repo create repo create acme/autoscan-kit"
  assert_contains "$log" "repo create repo create acme/repo-template"
  git --git-dir="$remote_root/acme-autoscan-kit.git" rev-parse --verify refs/heads/main >/dev/null
  git --git-dir="$remote_root/acme-repo-template.git" rev-parse --verify refs/heads/main >/dev/null
  assert_contains "$log" "api api -X PATCH repos/acme/repo-template -f is_template=true"
}

test_publish_updates_existing_repos_without_recreating() {
  local fixture="$TMP_ROOT/publish-update-fixture"
  local remote_root="$TMP_ROOT/publish-update-remotes"
  local log="$TMP_ROOT/publish-update.log"
  mkdir -p "$remote_root"
  : >"$log"
  prepare_publish_fixture "$fixture"
  seed_remote_repo "$remote_root/acme-autoscan-kit.git" "$TMP_ROOT/source-seed"
  seed_remote_repo "$remote_root/acme-repo-template.git" "$TMP_ROOT/template-seed"

  run_publish_with_fake_gh "$fixture" "$remote_root" "$log"

  assert_contains "$log" "repo view acme/autoscan-kit"
  assert_contains "$log" "repo view acme/repo-template"
  assert_not_contains "$log" "repo create"
  git --git-dir="$remote_root/acme-autoscan-kit.git" rev-parse --verify refs/heads/main >/dev/null
  git --git-dir="$remote_root/acme-repo-template.git" rev-parse --verify refs/heads/main >/dev/null
  assert_contains "$log" "api api -X PATCH repos/acme/repo-template -f is_template=true"
}

write_fake_gh_for_audit() {
  local bin_dir="$1"
  mkdir -p "$bin_dir"
  cat >"$bin_dir/gh" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
root="$GH_FIXROOT"
mangle() { printf '%s' "${1//\//-}"; }

if [[ "${1:-}" == "repo" && "${2:-}" == "list" ]]; then
  cat "$root/repolist.tsv"
  exit 0
fi

if [[ "${1:-}" == "api" ]]; then
  ep="${2:-}"
  ep="${ep%%\?*}"   # drop any query string (e.g. ?recursive=1)
  case "$ep" in
    repos/*/git/trees/*)
      repo="$(sed -E 's#^repos/(.+)/git/trees/.*#\1#' <<<"$ep")"
      cat "$root/$(mangle "$repo")/tree.txt"
      exit 0
      ;;
    repos/*/contents/*)
      repo="$(sed -E 's#^repos/(.+)/contents/.*#\1#' <<<"$ep")"
      path="$(sed -E 's#^repos/.+/contents/##' <<<"$ep")"
      f="$root/$(mangle "$repo")/contents/$path"
      [[ -f "$f" ]] && { cat "$f"; exit 0; } || exit 1
      ;;
  esac
fi

echo "unexpected gh invocation: $*" >&2
exit 2
SH
  chmod +x "$bin_dir/gh"
}

seed_audit_fixture() {
  # One repo, org/app on branch main, exercising every rule:
  #   - frontend/package.json + lockfile, with a "latest" specifier
  #   - service/go.mod with NO go.sum (missing lockfile)
  #   - Dockerfile pinned to :latest
  #   - dependabot.yml present, osv-scanner workflow absent
  local root="$1"
  local repo_dir="$root/org-app"
  mkdir -p "$repo_dir/contents/frontend" "$repo_dir/contents/service" \
           "$repo_dir/contents/.github"
  printf 'org/app\tmain\n' >"$root/repolist.tsv"
  cat >"$repo_dir/tree.txt" <<'EOF'
.github/dependabot.yml
Dockerfile
frontend/package.json
frontend/package-lock.json
service/go.mod
EOF
  printf '{"dependencies": {"react": "latest"}}\n' >"$repo_dir/contents/frontend/package.json"
  printf '{}\n' >"$repo_dir/contents/frontend/package-lock.json"
  printf 'module app\n' >"$repo_dir/contents/service/go.mod"
  printf 'FROM node:latest\n' >"$repo_dir/contents/Dockerfile"
  printf 'version: 2\n' >"$repo_dir/contents/.github/dependabot.yml"
}

test_audit_default_mode_skips_deep_checks() {
  local work="$TMP_ROOT/audit-default"
  local bin_dir="$work/bin"
  local fix="$work/fix"
  local out="$work/out.log"
  mkdir -p "$fix"
  write_fake_gh_for_audit "$bin_dir"
  seed_audit_fixture "$fix"

  PATH="$bin_dir:$PATH" GH_FIXROOT="$fix" "$ROOT/scripts/audit-repos.sh" org >"$out"

  assert_contains "$out" "ok      .github/dependabot.yml"
  assert_contains "$out" "MISSING .github/workflows/osv-scanner.yml"
  assert_not_contains "$out" "WARN"
}

test_audit_deep_flags_missing_lockfile_and_floating() {
  local work="$TMP_ROOT/audit-deep"
  local bin_dir="$work/bin"
  local fix="$work/fix"
  local out="$work/out.log"
  mkdir -p "$fix"
  write_fake_gh_for_audit "$bin_dir"
  seed_audit_fixture "$fix"

  PATH="$bin_dir:$PATH" GH_FIXROOT="$fix" "$ROOT/scripts/audit-repos.sh" org --deep >"$out"

  # go.mod with no go.sum is flagged
  assert_contains "$out" "service/go.mod"
  assert_contains "$out" "no lockfile"
  # floating "latest" in package.json is flagged
  assert_contains "$out" "frontend/package.json"
  assert_contains "$out" "floating"
  # :latest base image is flagged
  assert_contains "$out" "Dockerfile"
  assert_contains "$out" ":latest"
  # a manifest WITH its lockfile is not flagged as missing
  assert_not_contains "$out" "frontend/package.json — no lockfile"
}

run_test() {
  local name="$1"
  echo "==> $name"
  "$name"
}

run_test test_pre_commit_config_scans_each_filename_separately
run_test test_git_template_hook_uses_osv_v2_lockfile_invocation
run_test test_git_template_hook_scans_staged_content_not_worktree
run_test test_hook_warns_on_manifest_without_lockfile
run_test test_hook_quiet_when_manifest_has_lockfile
run_test test_hook_warns_on_floating_version_specifiers
run_test test_build_dist_preserves_existing_git_dirs
run_test test_publish_creates_missing_repos_and_pushes
run_test test_publish_updates_existing_repos_without_recreating
run_test test_audit_default_mode_skips_deep_checks
run_test test_audit_deep_flags_missing_lockfile_and_floating

echo "All tests passed."
