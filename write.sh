#!/bin/bash
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

cmd=$1
fast_mode=false
title_arg=""
for a in "${@:2}"; do
  if [ "$a" = "--fast" ]; then
    fast_mode=true
  elif [ -z "$title_arg" ]; then
    title_arg="$a"
  fi
done

script_dir=$(dirname "$0")
cd "$script_dir"

# switch branch (skip on fast)
current_branch=$(git branch --show-current)
if [ "$current_branch" != "feat/source-code" ]; then
  echo -e "${YELLOW}Switching to feat/source-code...${NC}"
  git switch feat/source-code
fi

# pull (skip on fast)
if [ "$fast_mode" = true ]; then
  echo -e "${YELLOW} fast model (--fast): skip pull${NC}"
else
  echo -e "${GREEN}Pulling latest...${NC}"
  git pull origin feat/source-code
fi

show_help() {
  echo -e "Usage: ./write.sh <命令> [参数] [--fast]"
  echo ""
  echo -e "${YELLOW}━━━ 自动执行的前置操作 ━━━${NC}"
  echo -e "  脚本启动后, 在执行任何命令之前会自动完成以下操作:"
  echo -e "  1. ${GREEN}分支检查${NC}  检测当前所在分支, 若不在 ${GREEN}feat/source-code${NC} 分支,"
  echo -e "               则自动执行 ${GREEN}git switch feat/source-code${NC} 切换过去"
  echo -e "  2. ${GREEN}拉取更新${NC}  自动执行 ${GREEN}git pull origin feat/source-code${NC},"
  echo -e "               确保本地代码与远程仓库保持同步, 避免后续冲突"
  echo ""
  echo -e "  ${YELLOW}任一命令后追加 ${GREEN}--fast${YELLOW} 可跳过第 2 步 pull (分支切换仍执行),"
  echo -e "  适合纯本地写作、不想等网络操作的场景:${NC}"
  echo -e "    ./write.sh new \"标题\" --fast"
  echo ""
  echo -e "${YELLOW}━━━ 可用命令 ━━━${NC}"
  echo ""
  echo -e "  ${GREEN}new${NC} \"标题\" [--fast]"
  echo -e "    创建一篇新的 Hexo 博客文章 (基于 scaffolds/post.md 模板)"
  echo ""
  echo -e "    • 生成文件: source/_posts/<标题>.md"
  echo -e "    • 文件自动填充 Front Matter: title, date, tags"
  echo -e "    • 标题必须用双引号包裹, 尤其包含空格或特殊字符时"
  echo -e "    • 加上 ${GREEN}--fast${NC} 跳过 pull, 直接创建 (快速模式)"
  echo -e "    • 创建后可用编辑器打开文件, 继续编写正文内容"
  echo ""
  echo -e "  示例:"
  echo -e "      ./write.sh new \"我的第一篇文章\""
  echo -e "      ./write.sh new \"Hello World\""
  echo -e "      ./write.sh new \"我的第一篇文章\" ${GREEN}--fast${NC}   # 跳过 pull 直接创建"
  echo ""
  echo -e "  ${GREEN}push${NC} \"提交说明\""
  echo -e "    将本地所有改动提交并推送到远程仓库 (feat/source-code 分支)"
  echo ""
  echo -e "    • 交互式确认流程:"
  echo -e "      1) 显示 ${GREEN}git status --short${NC} 的改动文件列表"
  echo -e "      2) 提示输入 ${GREEN}y/Y${NC} 确认, 其他按键或直接回车取消"
  echo -e "      3) 确认后依次执行: ${GREEN}git add -A${NC} → ${GREEN}git commit -m \"提交说明\"${NC} → ${GREEN}git push${NC}"
  echo -e "    • 提交说明不可为空, 否则脚本直接报错退出"
  echo ""
  echo -e "  示例:"
  echo -e "      ./write.sh push \"添加新文章\""
  echo -e "      ./write.sh push \"修复文章错别字\""
  echo ""
  echo -e "  ${GREEN}-h${NC} | ${GREEN}--help${NC}"
  echo -e "    显示本帮助信息"
  echo ""
  echo -e "${YELLOW}━━━ 注意事项 ━━━${NC}"
  echo -e "  • ${RED}push 命令会暂存并提交仓库内的全部改动${NC} (包括配置文件、"
  echo -e "    主题文件等), 提交前请务必核对改动列表, 避免误提交"
  echo -e "  • 远程分支为 ${GREEN}feat/source-code${NC}, 非 master/main 分支;"
  echo -e "    需手动合并或提 PR 到 master 后才会部署到线上"
  echo -e "  • 若本地与远程存在冲突, git pull 可能失败;"
  echo -e "    此时需手动解决冲突后重新运行脚本"
  echo -e "  • ${YELLOW}--fast 快速模式不执行 pull, 之后 push 前建议先正常跑一次"
  echo -e "    (不带 --fast) 让脚本完成 pull 同步, 避免推送被拒"
  echo -e "  • 本脚本依赖已安装的 ${GREEN}Hexo CLI${NC} (hexo 命令需在 PATH 中可用)"
}

case "$cmd" in
  -h|--help)
    show_help
    ;;
  push)
    if [ -z "$title_arg" ]; then
      echo -e "${RED}Usage: ./write.sh push \"commit message\"${NC}"
      exit 1
    fi
    commit_msg="$title_arg"
    echo -e "${YELLOW}Status:${NC}"
    git status --short
    echo ""
    read -p "Commit and push? [y/N] " confirm
    if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
      git add -A
      git commit -m "$commit_msg"
      git push origin feat/source-code
      echo -e "${GREEN}Pushed!${NC}"
    else
      echo "Cancelled."
    fi
    ;;
  new)
    if [ -z "$title_arg" ]; then
      echo -e "${RED}Usage: ./write.sh new \"article title\"${NC}"
      exit 1
    fi
    hexo new post "$title_arg"
    echo -e "${GREEN}Created: source/_posts/$title_arg.md${NC}"
    ;;
  *)
    echo -e "${RED}未知命令: $cmd${NC}"
    echo "可用命令: new \"标题\" | push \"提交说明\""
    echo "运行 ./write.sh -h 查看详细帮助"
    exit 1
    ;;
esac
