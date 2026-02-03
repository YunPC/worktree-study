# 🌳 Git Worktree + Claude 병렬 세션 Quick Reference

> 한 페이지 요약본 - 필요할 때 빠르게 참조하세요!

---

## 🔧 핵심 명령어 5가지

```bash
# 1. 새 브랜치와 함께 worktree 생성
git worktree add ../project-feature -b feature-name

# 2. 기존 브랜치로 worktree 생성
git worktree add ../project-hotfix hotfix-branch

# 3. worktree 목록 확인
git worktree list

# 4. worktree 삭제
git worktree remove ../project-feature

# 5. 수동 삭제된 worktree 정리
git worktree prune
```

---

## ⚡ Shell Alias (복사-붙여넣기용)

`~/.zshrc` 또는 `~/.bashrc`에 추가:

```bash
# === Git Worktree 단축키 ===

# 빠른 worktree 생성 후 이동
wtnew() {
    local base=$(basename $(git rev-parse --show-toplevel 2>/dev/null || pwd))
    local parent=$(dirname $(git rev-parse --show-toplevel 2>/dev/null || pwd))
    git worktree add "${parent}/${base}-$1" -b "$1"
    cd "${parent}/${base}-$1"
    echo "✅ Created and moved to: ${parent}/${base}-$1"
}

# 빠른 worktree 삭제
wtrm() {
    local base=$(basename $(git rev-parse --show-toplevel 2>/dev/null || pwd))
    local parent=$(dirname $(git rev-parse --show-toplevel 2>/dev/null || pwd))
    git worktree remove "${parent}/${base}-$1"
    echo "🗑️  Removed: ${parent}/${base}-$1"
}

# worktree 목록 보기
alias wtls='git worktree list'
```

**사용법:**
```bash
wtnew my-feature    # worktree 생성 후 이동
wtrm my-feature     # worktree 삭제
wtls                # worktree 목록 확인
```

---

## ❓ 자주 묻는 질문

### Q1: node_modules는 어떻게 되나요?
**A:** 각 worktree마다 별도로 `npm install` 필요합니다.
- 장점: 브랜치별로 다른 의존성 버전 사용 가능
- 단점: 디스크 용량을 더 사용

💡 **팁:** 용량이 걱정되면 `pnpm`을 사용하세요! (하드 링크로 공유)

### Q2: .env 파일은 어떻게 하나요?
**A:** `.gitignore`된 파일은 worktree 간 공유되지 않습니다.
```bash
# 새 worktree 생성 후 복사
cp ../main-project/.env .
```

💡 **팁:** 민감하지 않은 설정은 `.env.example`로 버전 관리하세요.

### Q3: IDE(VSCode)에서는 어떻게 사용하나요?
**A:** 각 worktree를 별도 VSCode 창으로 열면 됩니다.
```bash
code ../project-feature-a  # 새 창에서 열기
```
또는 VSCode에서 `File > Add Folder to Workspace`로 여러 worktree를 하나의 워크스페이스에서 관리할 수도 있습니다.

---

## 🔥 트러블슈팅

### 문제 1: "fatal: 'branch-name' is already checked out"
```bash
# 해결: 해당 브랜치가 이미 다른 worktree에서 체크아웃됨
git worktree list  # 어디서 사용 중인지 확인
```

### 문제 2: worktree 디렉토리를 직접 삭제했더니 에러
```bash
# 해결: prune으로 정리
git worktree prune
```

### 문제 3: "fatal: not a git repository"
```bash
# worktree 내부에서 git 명령어가 안 될 때
# → 원본 저장소(.git)가 삭제되었을 수 있음
# 해결: 원본 저장소 디렉토리 확인
```

---

## 📁 추천 디렉토리 구조

```
~/Documents/dev/
├── my-project/               # main (기본 저장소)
├── my-project-feature-a/     # feature-a worktree
├── my-project-feature-b/     # feature-b worktree
├── my-project-hotfix/        # hotfix worktree
└── my-project-analysis/      # 분석 전용 (항상 main 최신)
```

---

## 🤖 Claude 병렬 세션 워크플로우

```
┌─ 터미널 1 ──────────────────────┐
│ cd ~/dev/my-project            │
│ claude                         │
│ > "이 코드 분석해줘"           │
└────────────────────────────────┘

┌─ 터미널 2 ──────────────────────┐
│ cd ~/dev/my-project-feature-a  │
│ claude                         │
│ > "새 기능 구현해줘"           │
└────────────────────────────────┘

┌─ 터미널 3 ──────────────────────┐
│ cd ~/dev/my-project-feature-b  │
│ claude                         │
│ > "버그 수정해줘"              │
└────────────────────────────────┘
```

**장점:**
- 각 세션이 해당 브랜치 컨텍스트만 봄
- 동시에 여러 작업 진행 가능
- stash 없이 브랜치 전환 가능

---

## 📚 더 알아보기

- [Git Worktree 공식 문서](https://git-scm.com/docs/git-worktree)
- [Claude Code 문서](https://docs.anthropic.com/claude-code)

---

*마지막 업데이트: 2025.02*
