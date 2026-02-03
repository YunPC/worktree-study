---
marp: true
theme: default
paginate: true
backgroundColor: #1a1a2e
color: #eaeaea
style: |
  section {
    font-family: 'Pretendard', 'Apple SD Gothic Neo', sans-serif;
  }
  h1, h2 {
    color: #00d9ff;
  }
  code {
    background-color: #16213e;
    color: #00ff88;
  }
  pre {
    background-color: #16213e !important;
    border-radius: 8px;
    padding: 16px;
  }
  .columns {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 20px;
  }
  .highlight {
    color: #00ff88;
  }
  .warning {
    color: #ffcc00;
  }
---

# 🌳 Git Worktree + Claude
## 병렬 세션으로 생산성 극대화하기

<br>

**팀 스터디 세션**

---

# 😫 이런 경험 있으시죠?

<br>

> "feature-A 개발 중인데... 급한 hotfix 요청이 들어왔다"

<br>

```bash
# 일반적인 workflow
git stash                    # 😰 현재 작업 임시 저장
git checkout main
git pull
git checkout -b hotfix-123   # 🔄 컨텍스트 스위칭
# ... hotfix 작업 ...
git checkout feature-A
git stash pop               # 😵 다시 원래 작업으로
# "어디까지 했더라...?"
```

---

# 🎯 오늘의 해결책: Git Worktree

<br>

## **하나의 저장소, 여러 개의 작업 디렉토리**

<br>

- ✅ 브랜치마다 **독립된 디렉토리**
- ✅ **동시에** 여러 브랜치 작업 가능
- ✅ 각 디렉토리에서 **독립적인 Claude 세션**

---

# 📊 기존 방식 vs Worktree 방식

<br>

**기존 (git checkout)**
```
┌─────────────────────┐
│     my-project/     │  ← 한 번에 하나의 브랜치만!
│     (feature-A)     │
└─────────────────────┘
```

<br>

**Worktree 방식**
```
┌──────────────┐  ┌──────────────┐  ┌──────────────┐
│ my-project/  │  │ my-project-  │  │ my-project-  │
│   (main)     │  │  feature-a/  │  │  hotfix/     │
└──────────────┘  └──────────────┘  └──────────────┘
    Claude 1         Claude 2          Claude 3
```

---

# 🔧 핵심 명령어 4가지

<br>

```bash
# 1. Worktree 생성 (새 브랜치와 함께)
git worktree add ../my-project-feature -b feature-x

# 2. Worktree 목록 확인
git worktree list

# 3. Worktree 삭제
git worktree remove ../my-project-feature

# 4. 삭제된 worktree 정리
git worktree prune
```

---

# 🖥️ 라이브 데모

<br>

## 3가지 작업을 **동시에** 진행하기

<br>

| 터미널 | 디렉토리 | 브랜치 | 작업 |
|:---:|:---|:---:|:---|
| 1️⃣ | `worktree-demo/` | main | 코드 분석 |
| 2️⃣ | `worktree-demo-feature-a/` | feature-a | 기능 추가 |
| 3️⃣ | `worktree-demo-feature-b/` | feature-b | 버그 수정 |

---

# 🤖 Claude 병렬 세션

<br>

**각 터미널에서 독립적인 Claude 세션 실행:**

```
터미널 1 (main)
┌─────────────────────────────────────┐
│ $ claude                            │
│ > "이 프로젝트의 구조를 설명해줘"   │
└─────────────────────────────────────┘

터미널 2 (feature-a)
┌─────────────────────────────────────┐
│ $ claude                            │
│ > "utils.js에 로깅 함수 추가해줘"   │
└─────────────────────────────────────┘

터미널 3 (feature-b)
┌─────────────────────────────────────┐
│ $ claude                            │
│ > "README에 설치 방법 섹션 추가해줘"│
└─────────────────────────────────────┘
```

---

# ⚡ 생산성 팁: Shell Alias

<br>

**~/.zshrc에 추가:**

```bash
# 빠른 디렉토리 전환
alias wtmain='cd ~/Documents/dev/worktree-demo'
alias wta='cd ~/Documents/dev/worktree-demo-feature-a'
alias wtb='cd ~/Documents/dev/worktree-demo-feature-b'

# 새 worktree 빠르게 생성
wtnew() {
    git worktree add "../$(basename $(pwd))-$1" -b "$1"
    cd "../$(basename $(pwd))-$1"
}
# 사용: wtnew my-feature
```

---

# ❓ 자주 묻는 질문

<br>

**Q: node_modules는 어떻게 되나요?**
> 각 worktree에 **별도로 설치** 필요
> (용량 ↔ 독립성 트레이드오프)

<br>

**Q: .env 파일은?**
> gitignore된 파일은 공유 안됨
> 각 worktree에 **수동 복사** 필요

<br>

**Q: IDE에서는?**
> VSCode에서 각 worktree를 **별도 창**으로 열기

---

# 💡 고급 활용 팁

<br>

### 1. 전용 worktree 운영
- `project-analysis/` : 로그 확인, 데이터 분석 전용
- `project-review/` : 코드 리뷰 전용

<br>

### 2. 긴 빌드 분리
- 빌드 시간이 긴 브랜치는 별도 worktree에서 백그라운드 실행

<br>

### 3. CI 디버깅
- CI 실패 재현용 worktree 유지

---

# 📁 추천 디렉토리 구조

<br>

```
~/Documents/dev/
├── my-project/           # main (기본)
├── my-project-feature-x/ # feature-x worktree
├── my-project-hotfix/    # hotfix worktree
└── my-project-analysis/  # 분석 전용 worktree
```

<br>

> 💡 같은 상위 디렉토리에 두면 관리가 편합니다!

---

# 🛠️ 실습 시간

<br>

## 직접 해보기 (20분)

<br>

1. **셋업 스크립트 실행**
   ```bash
   bash ~/Documents/dev/worktree-study/setup-demo.sh
   ```

2. **터미널 3개 열고 각 worktree로 이동**

3. **각각 Claude 실행 후 작업 요청**

4. **PR 생성까지 진행해보기**

---

# 📋 체크리스트

<br>

### 발표자
- [ ] 셋업 스크립트 실행
- [ ] 터미널 3개 분할
- [ ] shell alias 적용

<br>

### 참가자
- [ ] Claude Code 설치 (`npm install -g @anthropic-ai/claude-code`)
- [ ] git 2.15 이상 버전 확인
- [ ] 터미널 다중 창 준비

---

# 🎉 정리

<br>

## Git Worktree + Claude = 🚀

<br>

- **컨텍스트 스위칭 제로**
- **병렬 작업**으로 생산성 ↑
- 각 작업에 **집중된 Claude 세션**

<br>

### 핵심 명령어
```bash
git worktree add <path> -b <branch>  # 생성
git worktree list                     # 목록
git worktree remove <path>            # 삭제
```

---

# 🙋 Q&A

<br>

## 질문 있으신가요?

<br>
<br>

📄 Quick Reference: `~/Documents/dev/worktree-study/quick-reference.md`

🧹 정리 스크립트: `~/Documents/dev/worktree-study/cleanup-demo.sh`
