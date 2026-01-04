#!/bin/bash

# 归档根目录
ARCHIVE_ROOT="/backingfiles/archive/TeslaCam"
# 阈值：剩余空间少于 4GB 时触发删除
THRESHOLD_GB=4

if [ ! -d "$ARCHIVE_ROOT" ]; then exit 0; fi

while true; do
    # 计算 /backingfiles 的剩余空间
    FREE_KB=$(df /backingfiles | awk 'NR==2 {print $4}')
    FREE_GB=$((FREE_KB / 1024 / 1024))

    if [ "$FREE_GB" -ge "$THRESHOLD_GB" ]; then
        break
    fi

    # 重点：按名称排序找到最旧的事件文件夹
    # 搜索 SavedClips 和 SentryClips 下的二级目录（日期时间文件夹）
    OLDEST_DIR=$(find "$ARCHIVE_ROOT" -mindepth 2 -maxdepth 2 -type d | sort | head -n 1)

    if [ -n "$OLDEST_DIR" ]; then
        echo "Low space (${FREE_GB}GB). Deleting: $OLDEST_DIR"
        rm -rf "$OLDEST_DIR"
    else
        # 如果事件文件夹删完了，尝试清理 RecentClips 里的文件
        OLDEST_FILE=$(find "$ARCHIVE_ROOT/RecentClips" -type f 2>/dev/null | sort | head -n 1)
        if [ -n "$OLDEST_FILE" ]; then
            rm -f "$OLDEST_FILE"
        else
            break
        fi
    fi
done
