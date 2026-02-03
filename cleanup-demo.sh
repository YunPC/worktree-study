#!/bin/bash

# Git Worktree + Claude 병렬 세션 데모 환경 정리 스크립트
# 실행: bash cleanup-demo.sh

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 로고 출력
echo -e "${RED}"
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║     Git Worktree + Claude 데모 환경 정리 스크립트         ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# 기본 경로 설정
BASE_DIR="${HOME}/Documents/dev"
PROJECT_NAME="worktree-demo"
PROJECT_DIR="${BASE_DIR}/${PROJECT_NAME}"

# 존재 여부 확인
if [ ! -d "${PROJECT_DIR}" ]; then
    echo -e "${YELLOW}⚠️  데모 프로젝트가 존재하지 않습니다.${NC}"
    echo "   경로: ${PROJECT_DIR}"
    exit 0
fi

echo ""
echo -e "${YELLOW}🗑️  다음 디렉토리들이 삭제됩니다:${NC}"
echo "───────────────────────────────────────"

# 현재 worktree 목록 표시
cd "${PROJECT_DIR}"
echo -e "${BLUE}현재 Worktree 목록:${NC}"
git worktree list 2>/dev/null || echo "  (worktree 정보 없음)"
echo ""

# 삭제될 디렉토리 목록
echo -e "${RED}삭제 예정:${NC}"
[ -d "${PROJECT_DIR}" ] && echo "  • ${PROJECT_DIR}"
[ -d "${PROJECT_DIR}-feature-a" ] && echo "  • ${PROJECT_DIR}-feature-a"
[ -d "${PROJECT_DIR}-feature-b" ] && echo "  • ${PROJECT_DIR}-feature-b"
echo ""

# 확인 프롬프트
read -p "정말 삭제하시겠습니까? (y/N): " confirm
if [[ $confirm != [yY] ]]; then
    echo "정리를 취소합니다."
    exit 0
fi

echo ""
echo -e "${YELLOW}정리 중...${NC}"
echo "───────────────────────────────────────"

# 1. Worktree 정리
echo "Step 1: Worktree 정리..."
cd "${PROJECT_DIR}" 2>/dev/null || true

if [ -d "${PROJECT_DIR}-feature-a" ]; then
    git worktree remove "${PROJECT_DIR}-feature-a" --force 2>/dev/null || rm -rf "${PROJECT_DIR}-feature-a"
    echo -e "  ${GREEN}✓${NC} feature-a worktree 삭제됨"
fi

if [ -d "${PROJECT_DIR}-feature-b" ]; then
    git worktree remove "${PROJECT_DIR}-feature-b" --force 2>/dev/null || rm -rf "${PROJECT_DIR}-feature-b"
    echo -e "  ${GREEN}✓${NC} feature-b worktree 삭제됨"
fi

git worktree prune 2>/dev/null || true

# 2. 메인 프로젝트 디렉토리 삭제
echo "Step 2: 메인 프로젝트 삭제..."
cd "${BASE_DIR}"
rm -rf "${PROJECT_DIR}"
echo -e "  ${GREEN}✓${NC} 메인 프로젝트 삭제됨"

# 3. 남은 worktree 디렉토리 정리 (안전을 위해)
if [ -d "${PROJECT_DIR}-feature-a" ]; then
    rm -rf "${PROJECT_DIR}-feature-a"
fi
if [ -d "${PROJECT_DIR}-feature-b" ]; then
    rm -rf "${PROJECT_DIR}-feature-b"
fi

echo ""
echo -e "${GREEN}✅ 정리 완료!${NC}"
echo ""

# Shell alias 제거 안내
echo -e "${BLUE}📝 Shell Alias 제거 안내${NC}"
echo "───────────────────────────────────────"
echo ""
echo "~/.zshrc 또는 ~/.bashrc에서 다음 내용을 수동으로 제거하세요:"
echo ""
echo -e "${YELLOW}# 삭제할 내용:${NC}"
cat << 'EOF'
# Worktree Demo 단축키
alias wtmain='cd ~/Documents/dev/worktree-demo'
alias wta='cd ~/Documents/dev/worktree-demo-feature-a'
alias wtb='cd ~/Documents/dev/worktree-demo-feature-b'

# wtnew 함수 (만약 추가했다면)
wtnew() { ... }
EOF
echo ""
echo "편집 후 적용:"
echo -e "  ${BLUE}source ~/.zshrc${NC}  또는  ${BLUE}source ~/.bashrc${NC}"
echo ""

echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  🧹 데모 환경 정리가 완료되었습니다.${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
