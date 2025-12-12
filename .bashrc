export https_proxy=http://127.0.0.1:7890 http_proxy=http://127.0.0.1:7890 all_proxy=socks5://127.0.0.1:7890
cut_video () {
    if [ $# -lt 3 ]; then
        echo "用法: cut_video <开始时间> <结束时间> <输入文件> [输出文件]"
        return 1
    fi

    START=$1
    END=$2
    INPUT=$3
    OUTPUT=${4:-"output.mp4"}

    ffmpeg -ss "$START" -to "$END" -i "$INPUT" -c copy "$OUTPUT"
}
search() {
    KEYWORD="$1"
    PATHDIR="${2:-.}"
    find "$PATHDIR" -type f -iname "*$KEYWORD*" 2>/dev/null
}
  
copy() {
  if [ $# -ne 1 ]; then
    echo "用法: copy <文件>"
    return 1
  fi
  
  if [ ! -f "$1" ]; then
    echo "错误: 文件 $1 不存在" >&2
    return 1
  fi
  
  pbcopy < "$1" && echo "已复制 $1 的内容到剪贴板"
}

  
paste() {
  if [ $# -ne 1 ]; then
    echo "用法: paste <文件或目录>"
    return 1
  fi

  local target="$1"
  
  # 如果是目录，在目录下创建 paste_YYYYMMDD_HHMMSS.txt 文件
  if [ -d "$target" ]; then
    local filename="paste_$(date +%Y%m%d_%H%M%S).txt"
    target="$target/$filename"
    pbpaste > "$target" && echo "已粘贴剪贴板内容到 $target"
  else
    # 检查并创建目录
    local dir=$(dirname "$target")
    if [ ! -d "$dir" ]; then
      mkdir -p "$dir"
    fi
    pbpaste > "$target" && echo "已粘贴剪贴板内容到 $target"
  fi
}

override() {
    # 获取剪贴板内容
    if command -v pbpaste &> /dev/null; then
        CONTENT=$(pbpaste)
    elif command -v xclip &> /dev/null; then
        CONTENT=$(xclip -selection clipboard -o 2>/dev/null)
    elif command -v xsel &> /dev/null; then
        CONTENT=$(xsel --clipboard --output 2>/dev/null)
    elif command -v powershell.exe &> /dev/null; then
        CONTENT=$(powershell.exe Get-Clipboard 2>/dev/null | tr -d "\r")
    else
        echo "❌ 请安装剪贴板工具:"
        echo "  Linux: sudo apt install xclip"
        echo "  macOS: 已内置"
        return 1
    fi

    if [ -z "$CONTENT" ]; then
        echo "❌ 剪贴板为空"
        return 1
    fi

    # 目标文件
    FILE="${1:-main.py}"

    # 备份
    if [ -f "$FILE" ]; then
        BACKUP="${FILE}.$(date +%H%M%S)"
        cp "$FILE" "$BACKUP"
        echo "📁 备份: $BACKUP"
    fi

    # 覆写
    echo "$CONTENT" > "$FILE"

    # 结果
    LINES=$(echo "$CONTENT" | wc -l)
    SIZE=$(echo "$CONTENT" | wc -c)
    echo "✅ 覆写: $FILE"
    echo "📊 ${LINES}行 ${SIZE}字节"
}
