# 🌳 Git Worktree + Claude 병렬 세션 스터디

> Git worktree를 활용하여 여러 브랜치에서 동시에 Claude Code 세션을 운영하는 방법을 학습하는 스터디 자료입니다.

## 📋 개요

이 레포지토리는 팀 스터디를 위한 자료로, 다음 내용을 다룹니다:

- **Git Worktree 기본 개념**: 하나의 저장소에서 여러 작업 디렉토리 운영
- **Claude 병렬 세션**: 각 worktree에서 독립적인 Claude Code 세션 실행
- **생산성 향상**: 컨텍스트 스위칭 없이 여러 작업 동시 진행

## 🎯 왜 Worktree인가?

### 기존 방식의 문제점
```bash
# 😰 feature-A 개발 중 급한 hotfix 요청
git stash
git checkout main
git checkout -b hotfix-123
# ... hotfix 작업 ...
git checkout feature-A
git stash pop  # "어디까지 했더라...?"
```

### Worktree 방식의 해결
```
┌──────────────┐  ┌──────────────┐  ┌──────────────┐
│ my-project/  │  │ my-project-  │  │ my-project-  │
│   (main)     │  │  feature-a/  │  │  hotfix/     │
└──────────────┘  └──────────────┘  └──────────────┘
    Claude 1         Claude 2          Claude 3
```

✅ 컨텍스트 스위칭 제로
✅ 병렬 작업으로 생산성 향상
✅ 각 작업에 집중된 Claude 세션

## 📁 프로젝트 구조

```
worktree-study/
├── README.md              # 이 파일
├── setup-demo.sh          # 데모 환경 자동 셋업 스크립트
├── cleanup-demo.sh        # 데모 환경 정리 스크립트
├── slides.md              # Marp 발표 슬라이드 (18장)
└── quick-reference.md     # 한 페이지 요약 (팀 배포용)
```

## 🚀 빠른 시작

### 1. 레포지토리 클론
```bash
git clone https://github.com/YunPC/worktree-study.git
cd worktree-study
```

### 2. 데모 환경 셋업
```bash
bash setup-demo.sh
```

이 스크립트는 다음을 자동으로 수행합니다:
- 샘플 프로젝트 생성 (`~/Documents/dev/worktree-demo`)
- 3개의 worktree 설정 (main, feature-a, feature-b)
- Shell alias 설정 안내

### 3. 병렬 Claude 세션 시작
```bash
# 터미널 1
cd ~/Documents/dev/worktree-demo
claude

# 터미널 2
cd ~/Documents/dev/worktree-demo-feature-a
claude

# 터미널 3
cd ~/Documents/dev/worktree-demo-feature-b
claude
```

### 4. 정리
```bash
bash cleanup-demo.sh
```

## 🔧 핵심 명령어

```bash
# Worktree 생성 (새 브랜치와 함께)
git worktree add ../project-feature -b feature-name

# Worktree 목록 확인
git worktree list

# Worktree 삭제
git worktree remove ../project-feature

# 수동 삭제 후 정리
git worktree prune
```

## 📊 발표 슬라이드 보기

[Marp](https://marp.app/)를 사용하여 슬라이드를 렌더링할 수 있습니다.

```bash
# Marp CLI 설치
npm install -g @marp-team/marp-cli

# HTML로 변환
marp slides.md -o slides.html

# 프레젠테이션 모드로 실행
marp -p slides.md
```

## ⚡ Shell Alias 추천

`~/.zshrc` 또는 `~/.bashrc`에 추가:

```bash
# 새 worktree 빠르게 생성
wtnew() {
    local base=$(basename $(git rev-parse --show-toplevel 2>/dev/null || pwd))
    local parent=$(dirname $(git rev-parse --show-toplevel 2>/dev/null || pwd))
    git worktree add "${parent}/${base}-$1" -b "$1"
    cd "${parent}/${base}-$1"
    echo "✅ Created: ${parent}/${base}-$1"
}

# worktree 목록 보기
alias wtls='git worktree list'
```

## ❓ FAQ

**Q: node_modules는 어떻게 되나요?**
A: 각 worktree마다 별도로 `npm install` 필요합니다. (`pnpm` 사용 시 하드링크로 공유 가능)

**Q: .env 파일은?**
A: `.gitignore`된 파일은 공유되지 않습니다. 새 worktree 생성 후 수동 복사 필요.

**Q: IDE에서는?**
A: VSCode에서 각 worktree를 별도 창으로 열거나, 하나의 워크스페이스에 추가할 수 있습니다.

## 📚 참고 자료

- [Git Worktree 공식 문서](https://git-scm.com/docs/git-worktree)
- [Claude Code 문서](https://docs.anthropic.com/claude-code)
- [Marp 공식 사이트](https://marp.app/)

## 📝 세션 정보

- **대상**: Git worktree를 처음 접하는 팀원
- **형식**: 라이브 데모 + 핸즈온 실습
- **예상 소요 시간**: 60-90분
- **준비물**: 터미널 2-3개, Claude Code 설치

## 📄 License

MIT License
