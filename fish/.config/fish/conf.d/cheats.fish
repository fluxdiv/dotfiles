# Printable cheatsheets for useful ways to use things
# Function names start with `cs_` so typing `cs_` makes
# Fish suggest them all

# TOOLS - tar / sed / man / find / ...
# ENV - shell / tmux
# GIT

# ==================================================================
# TOOLS
# ==================================================================

# rg
function cs_ripgrep
  cs_rg
end

function cs_rg
  echo ""
  echo "------- ripgrep -------"
  echo "Ignores defaults in `~/.rgignore`"
  echo -n "To bypass use: "
  set_color cyan
  echo "--no-ignore"
  set_color normal
  echo "-----------------------"
  echo ""

  set_color cyan
  echo "-C=1"
  set_color normal
  echo " - Only show 1 line above & below matches"
  echo ""

  set_color cyan
  echo "-g '!cosmos'"
  set_color normal
  echo "- Ignore directory named 'cosmos' anywhere"
  echo ""

  set_color cyan
  echo "-g '!*.html'"
  set_color normal
  echo "- Ignore all files with .html extension"
  echo ""
end

# tar
function cs_tar
    echo ""
    echo "tar  | create, extract, and manage archive files" 
    echo ""
    set_color cyan
    echo "tar -xz -O -f ~/path/to/zipped/file"
    set_color normal
    # echo "tar -xz -O -f ~/path/to/zipped/file" | bat -l=sh --theme="DarkNeon"
    echo "- Print content of file inside archive"
end

# find
function cs_find
  echo ""
  echo "find  | searching for files & directories"
  echo ""
  set_color cyan
  echo "find . -name \"node_modules\" -type d -prune"
  set_color normal
  echo "- List dirs under current with name node_modules"
end

# ==================================================================
# GIT etc
# ==================================================================

# git itself
function cs_git
  echo "------------------------------"
  echo "Logging"
  echo "------------------------------"
  set_color cyan
  echo "git log -3 --oneline"
  set_color normal
  echo "- Print 3 most recent commits SHORT"
  set_color cyan
  echo "git log -3"
  set_color normal
  echo "- Print 3 most recent commits MED"
  set_color cyan
  echo "git log -3 --stat"
  set_color normal
  echo "- Print 3 most recent commits LONG"
  echo ""
  echo "------------------------------"
  echo "Deleting Commits"
  echo "------------------------------"
  set_color cyan
  echo "git reset --hard HEAD~1"
  set_color normal
  echo "- All changes are thrown away"
  set_color cyan
  echo "git reset --mixed HEAD~1"
  set_color normal
  echo "- All changes become regular modified files (not staged)"
  set_color cyan
  echo "git reset --soft HEAD~1"
  set_color normal
  echo "- All changes go back to staged"
end

function cs_git_rebase
  echo "------------------------------"
  echo "Rebase example"
  echo "------------------------------"
  echo "1) Start interactive rebase for the last 2 commits:"
  set_color cyan
  echo "git rebase -i HEAD~2"
  set_color normal
  echo ""

  echo "2) Editor will open with something like:"
  set_color cyan
  echo "pick c662c86 fix: some commit msg"
  echo "pick 9f324b7 docs: blah"
  set_color normal
  echo ""

  echo "------------------"
  echo "commit msg edit"
  echo "------------------"
  echo "3a) File has instructions. For ex to update commit msg change to:"
  set_color cyan
  echo "modify c662c86 fix: some commit msg"
  echo "pick 9f324b7 docs: blah"
  set_color normal
  echo ""

  echo "4a) Save/close. Git will open another editor to modify commit msg"
  echo ""

  echo "5a) Lastly use:"
  set_color cyan
  echo "git push --force-wish-lease"
  set_color normal

  echo ""
  echo "------------------"
  echo "actual code edits"
  echo "------------------"
  echo "3b) To actually edit the repo, do edit instead of modify:"
  set_color cyan
  echo "edit c662c86 fix: some commit msg"
  echo "pick 9f324b7 docs: blah"
  set_color normal
  echo ""

  echo "4b) Then git will stop at that commit & put the repo in the state right after that commit"
  echo "    Make whatever changes then stage them via git add"
  set_color cyan
  echo "git add /path/to/changed_file"
  set_color normal
  echo ""

  echo "5b) Amend (use --no-edit to not change commit msg):"
  set_color cyan
  echo "git commit --amend"
  set_color normal
  echo ""

  echo "6b) Continue replaying the rest of the commits:"
  set_color cyan
  echo "git rebase --continue"
  set_color normal
  echo ""

  echo "7b) After it finishes:"
  set_color cyan
  echo "git push --force-with-lease"
  set_color normal
end

# Semver 

# Conventional Commits
function cs_conventionalcommits
  echo "https://www.conventionalcommits.org/en/v1.0.0/"
  echo ""
  echo "FIX!: Exclaim for BREAKING CHANGE (major in semver)"
  echo "FIX(parser): Can include scope"
  echo ""
  set_color cyan
  echo 'FIX     (patch in semver)'
  echo 'FEAT    (minor in semver)'
  echo 'TEST'
  echo 'BUILD'
  echo 'DOCS'
  echo 'CHORE'
  echo 'CI'
  echo 'PERF'
  echo 'REFACTOR'
  echo 'REVERT'
  echo 'STYLE'
  set_color normal
  echo ""
end

# git ignore
function cs_git_ignore
        echo "
- `foo` matches any file or directory with the name `foo` anywhere in the
  package. This is equivalent to the pattern `**/foo`.
- `/foo` matches any file or directory with the name `foo` only in the root of
  the package.
- `foo/` matches any *directory* with the name `foo` anywhere in the package.
- Common glob patterns like `*`, `?`, and `[]` are supported:
  - `*` matches zero or more characters except `/`.  For example, `*.html`
    matches any file or directory with the `.html` extension anywhere in the
    package.
  - `?` matches any character except `/`. For example, `foo?` matches `food`,
    but not `foo`.
  - `[]` allows for matching a range of characters. For example, `[ab]`
    matches either `a` or `b`. `[a-z]` matches letters a through z.
- `**/` prefix matches in any directory. For example, `**/foo/bar` matches the
  file or directory `bar` anywhere that is directly under directory `foo`.
- `/**` suffix matches everything inside. For example, `foo/**` matches all
  files inside directory `foo`, including all files in subdirectories below
  `foo`.
- `/**/` matches zero or more directories. For example, `a/**/b` matches
  `a/b`, `a/x/b`, `a/x/y/b`, and so on.
- `!` prefix negates a pattern. For example, a pattern of `src/*.rs` and
  `!foo.rs` would match all files with the `.rs` extension inside the `src`
  directory, except for any file named `foo.rs`.
" | bat -l=markdown --theme="DarkNeon"
end

# ==================================================================
# ENV
# ==================================================================

function cs_tmux
    echo "============= Attach session & detach others (-d) ==============="
    echo "tmux ls"
    echo "tmux attach -d -t 1 (1 is num of session from tmux ls)"
end

