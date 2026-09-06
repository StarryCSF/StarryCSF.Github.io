#!/bin/bash
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 本地预览叠加配置: busuanzi 统计等仅本地关闭; 部署(d)不加载它, 线上保持开启
LOCAL_CONFIG='--config _config.yml,_config.anzhiyu.yml,_config.local.yml'

# check: is true branch?
current_branch=$(git branch --show-current)
if [ "$current_branch" != "feat/source-code" ]; then
  echo -e "${RED}Error: Must run on feat/source-code branch!${NC}"
  echo "Current: $current_branch"
  echo "Run: git switch feat/source-code"
  exit 1
fi

show_help() {
  echo ""
  echo -e "用法: ./run.sh [命令]"
  echo ""
  echo -e "${YELLOW}━━━ 自动执行的前置检查 ━━━${NC}"
  echo -e "  脚本启动后, 在执行任何命令之前会自动完成以下检查:"
  echo -e "  1. ${GREEN}分支检查${NC}  检测当前所在分支, 必须在 ${GREEN}feat/source-code${NC} 分支上,"
  echo -e "               否则直接报错退出 (不会自动切换)"
  echo -e "  2. ${GREEN}依赖检查${NC}  若 ${GREEN}node_modules${NC} 目录不存在,"
  echo -e "               自动执行 ${GREEN}npm install${NC} 安装依赖"
  echo ""
  echo -e "${YELLOW}━━━ 可用命令 ━━━${NC}"
  echo ""
  echo -e "  ${GREEN}s${NC} | ${GREEN}server${NC}"
  echo -e "    启动本地预览服务器, 默认地址: ${GREEN}http://localhost:4000${NC}"
  echo -e "    支持实时预览, 修改源文件后浏览器自动刷新"
  echo -e "    加载 ${GREEN}_config.local.yml${NC}: 本地预览关闭访问统计(busuanzi)"
  echo ""
  echo -e "  ${GREEN}g${NC} | ${GREEN}generate${NC}"
  echo -e "    清理缓存并生成静态文件到 ${GREEN}public/${NC} 目录"
  echo -e "    执行流程: ${GREEN}hexo clean${NC} → ${GREEN}hexo generate${NC}"
  echo ""
  echo -e "  ${GREEN}d${NC} | ${GREEN}deploy${NC}"
  echo -e "    清理缓存后将静态文件部署到 ${GREEN}master${NC} 分支 (线上正式环境)"
  echo -e "    部署地址: ${GREEN}https://starrycsf.github.io${NC}"
  echo -e "    执行流程: ${GREEN}hexo clean${NC} → ${GREEN}hexo deploy${NC}"
  echo -e "    需要交互确认: 输入 ${GREEN}y/Y${NC} 开始部署, 其他按键或直接回车取消"
  echo ""
  echo -e "  ${GREEN}clean${NC}"
  echo -e "    仅清理 Hexo 缓存 (${GREEN}hexo clean${NC}), 删除 public/ 和 .cache/ 目录"
  echo ""
  echo -e "  ${GREEN}无参数${NC} (默认)"
  echo -e "    开发模式: ${GREEN}hexo clean${NC} → ${GREEN}hexo generate${NC} → ${GREEN}hexo server${NC}"
  echo -e "    适用于日常写文章时本地预览, 一条命令完成清理、生成、启动服务"
  echo ""
  echo -e "  ${GREEN}-h${NC} | ${GREEN}--help${NC}"
  echo -e "    显示本帮助信息"
  echo ""
  echo -e "${YELLOW}━━━ 注意事项 ━━━${NC}"
  echo -e "  • 本脚本必须在 ${GREEN}feat/source-code${NC} 分支上运行, 与 ${GREEN}write.sh${NC} 不同,"
  echo -e "    这里不会自动切换分支, 需手动执行 ${GREEN}git switch feat/source-code${NC}"
  echo -e "  • ${RED}deploy 会直接将内容推送到 master 分支${NC}, 推送前请确认内容正确"
  echo -e "  • 部署依赖 ${GREEN}hexo-deployer-git${NC} 插件, 配置在 _config.yml 中"
  echo -e "  • 本地预览(s/g/默认)会叠加 ${GREEN}_config.local.yml${NC}: 访问统计本地关闭,"
  echo -e "    部署(d)不加载它, 线上统计正常开启"
  echo -e "  • 若本地与远程存在冲突, 部署可能失败; 需手动解决冲突后重试"
}

# check: is node_modules found?
if [ ! -d "node_modules" ]; then
  echo -e "${YELLOW}Warning: node_modules not found, running npm install...${NC}"
  npm install
fi

flag=$1

case "$flag" in
  -h|--help)
    show_help
    ;;
  clean)
    echo -e "${GREEN}Cleaning...${NC}"
    hexo clean
    ;;
  d|deploy)
    echo -e "${YELLOW}Ready to deploy to master branch...${NC}"
    read -p "Are you sure? [y/N] " confirm
    if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
      hexo clean && hexo deploy
      echo -e "${GREEN}Deployed! Check: https://starrycsf.github.io${NC}"
    else
      echo "Cancelled."
    fi
    ;;
  g|generate)
    echo -e "${GREEN}Generating static files...${NC}"
    hexo clean && hexo generate $LOCAL_CONFIG
    echo -e "${GREEN}Done! Files in public/${NC}"
    ;;
  s|server)
    echo -e "${GREEN}Starting server (http://localhost:4000)...${NC}"
    hexo clean && hexo server $LOCAL_CONFIG
    ;;
  *)
    # default: clean → generate → server
    echo -e "${GREEN}Development mode: clean → generate → server${NC}"
    hexo clean && hexo generate && hexo server $LOCAL_CONFIG
    ;;
esac
