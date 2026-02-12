#!/bin/bash
# Media Cleanup Script for OpenClaw
# Auto-cleanup old media files to prevent disk space issues

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/cleanup.conf"
MEDIA_DIR="${OPENCLAW_MEDIA_DIR:-$HOME/.openclaw/media}"

# Default settings
RETENTION_COUNT=20
RETENTION_DAYS=7
AUTO_CLEANUP=true
KEEP_BACKUP=true
BACKUP_COUNT=5

# Load config if exists
if [[ -f "$CONFIG_FILE" ]]; then
    source "$CONFIG_FILE"
fi

# Help
show_help() {
    cat << EOF
Usage: cleanup-media.sh [OPTIONS]

自动清理 OpenClaw 媒体文件，防止 Mac mini 磁盘空间不足。

Options:
  --dry-run          模拟运行，不实际删除
  --all              清理所有媒体文件（包括备份）
  --backup-only      只清理备份目录
  --help             显示帮助

Configuration (~/.openclaw/skills/stt-whisper/cleanup.conf):
  RETENTION_COUNT=20    保留最近N个文件
  RETENTION_DAYS=7      删除超过N天的文件
  AUTO_CLEANUP=true     TTS后自动清理
  KEEP_BACKUP=true      保留最近N个备份
  BACKUP_COUNT=5        备份文件数量

Examples:
  cleanup-media.sh              # 按配置清理
  cleanup-media.sh --dry-run    # 查看会删除哪些文件
  cleanup-media.sh --all        # 清理所有（紧急释放空间）
EOF
}

# Count files
count_media_files() {
    find "$MEDIA_DIR" -type f \( -name "*.mp3" -o -name "*.mp4" -o -name "*.ogg" -o -name "*.wav" -o -name "*.webm" \) 2>/dev/null | wc -l
}

# Get total size
get_media_size() {
    du -sh "$MEDIA_DIR" 2>/dev/null | cut -f1
}

# Clean by count (keep most recent N)
cleanup_by_count() {
    local dry_run="${1:-false}"
    local count=$(count_media_files)
    
    if [[ $count -le $RETENTION_COUNT ]]; then
        echo "文件数量 ($count) 未超过限制 ($RETENTION_COUNT)，跳过按数量清理"
        return 0
    fi
    
    local to_delete=$((count - RETENTION_COUNT))
    echo "按数量清理: 保留 $RETENTION_COUNT 个，删除 $to_delete 个"
    
    if [[ "$dry_run" == "true" ]]; then
        echo "[DRY-RUN] 会删除以下文件:"
        find "$MEDIA_DIR" -type f \( -name "*.mp3" -o -name "*.mp4" -o -name "*.ogg" -o -name "*.wav" -o -name "*.webm" \) -print0 2>/dev/null | \
            xargs -0 ls -lt | tail -n "$to_delete" | awk '{print "  -", $NF}'
    else
        find "$MEDIA_DIR" -type f \( -name "*.mp3" -o -name "*.mp4" -o -name "*.ogg" -o -name "*.wav" -o -name "*.webm" \) -print0 2>/dev/null | \
            xargs -0 ls -lt | tail -n "$to_delete" | awk '{print $NF}' | while read -r file; do
            rm -f "$file"
            echo "  删除: $(basename "$file")"
        done
    fi
}

# Clean by age (delete files older than N days)
cleanup_by_age() {
    local dry_run="${1:-false}"
    
    echo "按时间清理: 删除超过 $RETENTION_DAYS 天的文件"
    
    if [[ "$dry_run" == "true" ]]; then
        echo "[DRY-RUN] 会删除以下文件:"
        find "$MEDIA_DIR" -type f \( -name "*.mp3" -o -name "*.mp4" -o -name "*.ogg" -o -name "*.wav" -o -name "*.webm" \) -mtime +$RETENTION_DAYS 2>/dev/null | while read -r file; do
            echo "  - $(basename "$file") ($(stat -f%Sm "$file" 2>/dev/null || stat -c%y "$file" 2>/dev/null | cut -d' ' -f1))"
        done
    else
        local deleted=0
        find "$MEDIA_DIR" -type f \( -name "*.mp3" -o -name "*.mp4" -o -name "*.ogg" -o -name "*.wav" -o -name "*.webm" \) -mtime +$RETENTION_DAYS -delete 2>/dev/null
        echo "  已删除超过 $RETENTION_DAYS 天的文件"
    fi
}

# Clean backup directory
cleanup_backup() {
    local dry_run="${1:-false}"
    local backup_dir="$MEDIA_DIR/backup"
    
    if [[ ! -d "$backup_dir" ]]; then
        return 0
    fi
    
    local count=$(find "$backup_dir" -type f 2>/dev/null | wc -l)
    
    if [[ $count -le $BACKUP_COUNT ]]; then
        return 0
    fi
    
    local to_delete=$((count - BACKUP_COUNT))
    echo "备份清理: 保留 $BACKUP_COUNT 个，删除 $to_delete 个"
    
    if [[ "$dry_run" == "true" ]]; then
        echo "[DRY-RUN] 会删除以下备份:"
        find "$backup_dir" -type f -print0 2>/dev/null | xargs -0 ls -t | tail -n "$to_delete" | while read -r file; do
            echo "  - $(basename "$file")"
        done
    else
        find "$backup_dir" -type f -print0 2>/dev/null | xargs -0 ls -t | tail -n "$to_delete" | while read -r file; do
            rm -f "$backup_dir/$file"
            echo "  删除备份: $(basename "$file")"
        done
    fi
}

# Clean all media files (emergency)
cleanup_all() {
    local dry_run="${1:-false}"
    
    echo "⚠️  紧急清理: 删除所有媒体文件"
    
    if [[ "$dry_run" == "true" ]]; then
        echo "[DRY-RUN] 会删除以下所有文件:"
        find "$MEDIA_DIR" -type f \( -name "*.mp3" -o -name "*.mp4" -o -name "*.ogg" -o -name "*.wav" -o -name "*.webm" \) 2>/dev/null | while read -r file; do
            echo "  - $(basename "$file")"
        done
    else
        rm -rf "$MEDIA_DIR"/*
        echo "✅ 所有媒体文件已删除"
    fi
}

# Post-TTS cleanup hook (called after TTS generation)
post_tts_cleanup() {
    if [[ "$AUTO_CLEANUP" != "true" ]]; then
        return 0
    fi
    
    local count=$(count_media_files)
    
    # If over threshold, do quick cleanup
    if [[ $count -gt $((RETENTION_COUNT + 5)) ]]; then
        cleanup_by_count false > /dev/null 2>&1
    fi
    
    # Always cleanup old files
    find "$MEDIA_DIR" -type f \( -name "*.mp3" -o -name "*.mp4" -o -name "*.ogg" -o -name "*.wav" -o -name "*.webm" \) -mtime +$RETENTION_DAYS -delete 2>/dev/null
}

# Main
main() {
    local dry_run=false
    local clean_all=false
    local backup_only=false
    
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            --dry-run)
                dry_run=true
                shift
                ;;
            --all)
                clean_all=true
                shift
                ;;
            --backup-only)
                backup_only=true
                shift
                ;;
            --help)
                show_help
                exit 0
                ;;
            *)
                echo "Unknown option: $1"
                show_help
                exit 1
                ;;
        esac
    done
    
    # Check media directory exists
    if [[ ! -d "$MEDIA_DIR" ]]; then
        echo "媒体目录不存在: $MEDIA_DIR"
        exit 0
    fi
    
    echo "🧹 OpenClaw 媒体文件清理"
    echo "=========================="
    echo "媒体目录: $MEDIA_DIR"
    echo "当前文件数: $(count_media_files)"
    echo "当前大小: $(get_media_size)"
    echo ""
    
    if [[ "$clean_all" == "true" ]]; then
        cleanup_all "$dry_run"
    elif [[ "$backup_only" == "true" ]]; then
        cleanup_backup "$dry_run"
    else
        # Normal cleanup
        cleanup_by_age "$dry_run"
        echo ""
        cleanup_by_count "$dry_run"
        echo ""
        cleanup_backup "$dry_run"
    fi
    
    echo ""
    echo "=========================="
    echo "清理后文件数: $(count_media_files)"
    echo "清理后大小: $(get_media_size)"
}

# If script is sourced, export functions
if [[ "${BASH_SOURCE[0]}" != "${0}" ]]; then
    export -f post_tts_cleanup
else
    main "$@"
fi
