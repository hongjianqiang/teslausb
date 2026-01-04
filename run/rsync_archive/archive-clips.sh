#!/bin/bash -eu

while [ -n "${1+x}" ]
do
  if ! (rsync -avhRL --timeout=60 --remove-source-files --no-perms --omit-dir-times \
        --stats --log-file=/tmp/archive-rsync-cmd.log --ignore-missing-args \
        --files-from="$2" "$1" "$RSYNC_USER@$RSYNC_SERVER:$RSYNC_PATH" &> /tmp/rsynclog || [[ "$?" = "24" ]] )
  then
    cat /tmp/archive-rsync-cmd.log /tmp/rsynclog > /tmp/archive-error.log
    exit 1
  fi
  shift 2
done

# 只有当归档目标是本地回环地址时，才强制触发“不可达”信号
if [ "${RSYNC_SERVER:-}" = "127.0.0.1" ] || [ "${RSYNC_SERVER:-}" = "localhost" ]
then
    # 1. 尝试同步时间（确保清理时的日志或判断尽可能准确）
    if [ -x "/root/bin/sync_time_from_tesla.sh" ]; then
        /root/bin/sync_time_from_tesla.sh >> /tmp/archive-rsync-cmd.log 2>&1 || true
    fi

    # 2. 执行空间清理
    # 既然归档刚完成，此时是检查并清理旧视频的最佳时机
    if [ -x "/root/bin/clean_local_archive.sh" ]; then
        echo "Running local archive cleanup..." >> /tmp/archive-rsync-cmd.log
        /root/bin/clean_local_archive.sh >> /tmp/archive-rsync-cmd.log 2>&1 || true
    fi

    # 3. 强制触发下一次循环信号
    touch /tmp/archive_is_unreachable
fi
