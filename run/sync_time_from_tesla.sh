#!/bin/bash

# 定义特斯拉录像所在的挂载点（archiveloop 会挂载到这里）
CAM_MOUNT="/mnt/cam"
RECENT_CLIPS="$CAM_MOUNT/TeslaCam/RecentClips"

# 1. 检查目录是否存在
if [ ! -d "$RECENT_CLIPS" ]; then
    # 如果此时没挂载，尝试寻找快照目录作为备选
    RECENT_CLIPS=$(ls -d /backingfiles/snapshots/snap-*/mnt/TeslaCam/RecentClips 2>/dev/null | tail -n 1)
fi

if [ -z "$RECENT_CLIPS" ] || [ ! -d "$RECENT_CLIPS" ]; then
    echo "未发现录像目录，无法同步时间。"
    exit 1
fi

# 2. 找到最新的一个 mp4 文件
# 特斯拉文件名格式: YYYY-MM-DD_HH-mm-ss-camera.mp4
LATEST_FILE=$(ls -1 "$RECENT_CLIPS"/*.mp4 2>/dev/null | sort | tail -n 1)

if [ -z "$LATEST_FILE" ]; then
    echo "文件夹内存放的录像为空，无法提取时间。"
    exit 1
fi

# 3. 提取文件名中的日期和时间
# 从路径中提取文件名: 2025-05-20_14-30-05-front.mp4
FILENAME=$(basename "$LATEST_FILE")

# 使用 cut 或 sed 提取前 19 个字符: 2025-05-20_14-30-05
DATE_PART=$(echo "$FILENAME" | cut -c 1-10)    # 2025-05-20
TIME_PART=$(echo "$FILENAME" | cut -c 12-19 | tr '-' ':') # 14:30:05

# 4. 构造 date 命令识别的格式并设置时间
# 最终格式: 2025-05-20 14:30:05
TARGET_TIME="$DATE_PART $TIME_PART"

echo "从录像中提取到最新时间: $TARGET_TIME"
date -s "$TARGET_TIME"

# 5. 同时更新 fake-hwclock，防止重启后时间跳回太远
if command -v fake-hwclock > /dev/null; then
    fake-hwclock save
fi
