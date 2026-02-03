#!/bin/bash

# Git Worktree + Claude 병렬 세션 데모 환경 셋업 스크립트
# 실행: bash setup-demo.sh

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 로고 출력
echo -e "${BLUE}"
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║     Git Worktree + Claude 병렬 세션 데모 환경 셋업        ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# 기본 경로 설정
BASE_DIR="${HOME}/Documents/dev"
PROJECT_NAME="worktree-demo"
PROJECT_DIR="${BASE_DIR}/${PROJECT_NAME}"

# 이미 존재하는지 확인
if [ -d "${PROJECT_DIR}" ]; then
    echo -e "${YELLOW}⚠️  ${PROJECT_DIR} 디렉토리가 이미 존재합니다.${NC}"
    read -p "삭제하고 새로 생성할까요? (y/N): " confirm
    if [[ $confirm == [yY] ]]; then
        echo -e "${YELLOW}기존 디렉토리 정리 중...${NC}"
        # worktree들 먼저 정리
        if [ -d "${PROJECT_DIR}/.git" ]; then
            cd "${PROJECT_DIR}" 2>/dev/null && git worktree prune 2>/dev/null || true
        fi
        rm -rf "${PROJECT_DIR}"
        rm -rf "${PROJECT_DIR}-feature-a"
        rm -rf "${PROJECT_DIR}-feature-b"
    else
        echo "셋업을 취소합니다."
        exit 0
    fi
fi

echo ""
echo -e "${GREEN}📁 Step 1: 샘플 프로젝트 생성${NC}"
echo "───────────────────────────────────────"

mkdir -p "${PROJECT_DIR}"
cd "${PROJECT_DIR}"

# Git 초기화
git init
git config user.email "demo@example.com" 2>/dev/null || true
git config user.name "Demo User" 2>/dev/null || true

# README.md 생성
cat > README.md << 'EOF'
# Worktree Demo Project

Git worktree와 Claude 병렬 세션 학습을 위한 샘플 프로젝트입니다.

## 프로젝트 구조

```
worktree-demo/
├── src/
│   ├── index.js      # 메인 엔트리 포인트
│   ├── utils.js      # 유틸리티 함수
│   └── config.js     # 설정 파일
├── tests/
│   └── index.test.js # 테스트 파일
└── package.json
```

## 실행 방법

```bash
npm install
npm start
```
EOF

# package.json 생성
cat > package.json << 'EOF'
{
  "name": "worktree-demo",
  "version": "1.0.0",
  "description": "Git worktree demo project",
  "main": "src/index.js",
  "scripts": {
    "start": "node src/index.js",
    "test": "node tests/index.test.js"
  },
  "keywords": ["demo", "worktree"],
  "license": "MIT"
}
EOF

# src 디렉토리 및 파일 생성
mkdir -p src tests

cat > src/index.js << 'EOF'
// Worktree Demo - Main Entry Point
const { greet, formatDate } = require('./utils');
const config = require('./config');

function main() {
    console.log('='.repeat(40));
    console.log(greet(config.defaultUser));
    console.log(`현재 시간: ${formatDate(new Date())}`);
    console.log(`환경: ${config.environment}`);
    console.log('='.repeat(40));
}

main();
EOF

cat > src/utils.js << 'EOF'
// 유틸리티 함수 모음

function greet(name) {
    return `안녕하세요, ${name}님!`;
}

function formatDate(date) {
    return date.toLocaleDateString('ko-KR', {
        year: 'numeric',
        month: 'long',
        day: 'numeric',
        weekday: 'long'
    });
}

function sleep(ms) {
    return new Promise(resolve => setTimeout(resolve, ms));
}

module.exports = { greet, formatDate, sleep };
EOF

cat > src/config.js << 'EOF'
// 설정 파일

module.exports = {
    environment: process.env.NODE_ENV || 'development',
    defaultUser: 'Guest',
    version: '1.0.0',
    features: {
        logging: true,
        analytics: false
    }
};
EOF

cat > tests/index.test.js << 'EOF'
// 간단한 테스트 파일
const { greet, formatDate } = require('../src/utils');

function test(name, fn) {
    try {
        fn();
        console.log(`✅ ${name}`);
    } catch (error) {
        console.log(`❌ ${name}: ${error.message}`);
    }
}

function assertEqual(actual, expected) {
    if (actual !== expected) {
        throw new Error(`Expected "${expected}" but got "${actual}"`);
    }
}

// 테스트 실행
console.log('\n🧪 Running tests...\n');

test('greet should return greeting message', () => {
    assertEqual(greet('홍길동'), '안녕하세요, 홍길동님!');
});

test('formatDate should format date correctly', () => {
    const date = new Date('2024-01-15');
    const result = formatDate(date);
    assertEqual(result.includes('2024'), true);
});

console.log('\n✨ Tests completed!\n');
EOF

# .gitignore 생성
cat > .gitignore << 'EOF'
node_modules/
.env
.DS_Store
*.log
dist/
EOF

# 초기 커밋
git add .
git commit -m "Initial commit: 프로젝트 기본 구조 설정"

echo -e "${GREEN}✅ 샘플 프로젝트 생성 완료!${NC}"
echo ""

echo -e "${GREEN}🌳 Step 2: Worktree 생성${NC}"
echo "───────────────────────────────────────"

# feature-a worktree 생성
echo "feature-a worktree 생성 중..."
git worktree add "${PROJECT_DIR}-feature-a" -b feature-a
echo -e "  → ${PROJECT_DIR}-feature-a ${GREEN}[feature-a]${NC}"

# feature-b worktree 생성
echo "feature-b worktree 생성 중..."
git worktree add "${PROJECT_DIR}-feature-b" -b feature-b
echo -e "  → ${PROJECT_DIR}-feature-b ${GREEN}[feature-b]${NC}"

echo ""
echo -e "${GREEN}✅ Worktree 생성 완료!${NC}"
echo ""

# Worktree 목록 표시
echo -e "${BLUE}📋 현재 Worktree 목록:${NC}"
echo "───────────────────────────────────────"
git worktree list
echo ""

echo -e "${GREEN}🚀 Step 3: Shell Alias 설정 안내${NC}"
echo "───────────────────────────────────────"
echo ""
echo "아래 내용을 ~/.zshrc 또는 ~/.bashrc에 추가하세요:"
echo ""
echo -e "${YELLOW}# Worktree Demo 단축키${NC}"
echo "alias wtmain='cd ${PROJECT_DIR}'"
echo "alias wta='cd ${PROJECT_DIR}-feature-a'"
echo "alias wtb='cd ${PROJECT_DIR}-feature-b'"
echo ""
echo "# Worktree 빠른 생성 함수"
cat << 'FUNC'
wtnew() {
    local base=$(basename $(git rev-parse --show-toplevel 2>/dev/null || pwd))
    local parent=$(dirname $(git rev-parse --show-toplevel 2>/dev/null || pwd))
    git worktree add "${parent}/${base}-$1" -b "$1"
    cd "${parent}/${base}-$1"
    echo "✅ Created and moved to: ${parent}/${base}-$1"
}
FUNC
echo ""

echo -e "${GREEN}🎯 Step 4: 다음 단계${NC}"
echo "───────────────────────────────────────"
echo ""
echo "1. 터미널 3개를 열고 각각 다음 디렉토리로 이동:"
echo -e "   ${BLUE}cd ${PROJECT_DIR}${NC}          # main 브랜치"
echo -e "   ${BLUE}cd ${PROJECT_DIR}-feature-a${NC} # feature-a 브랜치"
echo -e "   ${BLUE}cd ${PROJECT_DIR}-feature-b${NC} # feature-b 브랜치"
echo ""
echo "2. 각 터미널에서 Claude 실행:"
echo -e "   ${BLUE}claude${NC}"
echo ""
echo "3. 각 세션에 다른 작업 요청:"
echo "   • 세션 1 (main):      \"이 프로젝트의 구조를 설명해줘\""
echo "   • 세션 2 (feature-a): \"src/utils.js에 로깅 함수를 추가해줘\""
echo "   • 세션 3 (feature-b): \"README에 설치 방법 섹션을 추가해줘\""
echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  🎉 셋업 완료! 병렬 세션 데모를 시작할 준비가 되었습니다.${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
